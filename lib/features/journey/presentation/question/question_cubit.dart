import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/audio/guide_audio_player.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/notifications/application_alerts.dart';
import '../../../session/domain/entities/user.dart';
import '../../../voice/domain/voice.dart';
import '../../../voice/domain/voice_answer_coordinator.dart';
import '../../domain/entities/answer.dart';
import '../../domain/entities/loan_config.dart';
import '../../domain/repositories/answer_repository.dart';
import '../../domain/usecases/answer_validator.dart';
import '../../domain/usecases/journey_snapshot.dart';
import '../../domain/usecases/section_rules.dart';
import '../../domain/usecases/sync_section_progress.dart';

/// One-shot things the screen must react to.
enum QuestionEffect { needKey, micDenied, noSpeech }

class QuestionState extends Equatable {
  const QuestionState({
    required this.section,
    required this.index,
    this.journey,
    this.errors = const {},
    this.listening = false,
    this.guideSpeaking = false,
    this.guideMuted = false,
    this.effect,
    this.effectSeq = 0,
  });

  final SectionConfig section;
  final int index;
  final JourneySnapshot? journey;

  /// Validation errors for values typed but not saved, by question id.
  final Map<String, AnswerError> errors;

  /// The mic is open for the current question (held here, never in the DB).
  final bool listening;
  final bool guideSpeaking;
  final bool guideMuted;
  final QuestionEffect? effect;
  final int effectSeq;

  QuestionConfig get question => section.questions[index];
  Answer? answerFor(String questionId) => journey?.answer(questionId);
  Answer? get answer => answerFor(question.id);
  AnswerError? get error => errors[question.id];
  bool get isFirst => index == 0;
  bool get isLast => index == section.questions.length - 1;
  bool get editable =>
      journey != null && canEditSection(journey!.app, journey!.statusOf(section.id));
  int get answered => journey == null ? 0 : answeredCount(section, journey!);

  /// Other questions in this section still uploading / processing / failed.
  List<(int, QuestionConfig, Answer)> get otherPending => [
    for (var i = 0; i < section.questions.length; i++)
      if (i != index)
        if (answerFor(section.questions[i].id) case final a?
            when a.status.isPending || a.status == ProcessingStatus.failed)
          (i, section.questions[i], a),
  ];

  QuestionState copyWith({
    int? index,
    JourneySnapshot? journey,
    Map<String, AnswerError>? errors,
    bool? listening,
    bool? guideSpeaking,
    bool? guideMuted,
    QuestionEffect? effect,
  }) => QuestionState(
    section: section,
    index: index ?? this.index,
    journey: journey ?? this.journey,
    errors: errors ?? this.errors,
    listening: listening ?? this.listening,
    guideSpeaking: guideSpeaking ?? this.guideSpeaking,
    guideMuted: guideMuted ?? this.guideMuted,
    effect: effect ?? this.effect,
    effectSeq: effect == null ? effectSeq : effectSeq + 1,
  );

  @override
  List<Object?> get props => [
    section.id, index, journey?.app, journey?.answers, journey?.sections, errors,
    listening, guideSpeaking, guideMuted, effectSeq,
  ];
}

/// One question at a time. Typed, chip, keypad and picker answers autosave;
/// spoken answers go to the [VoiceAnswerCoordinator].
class QuestionCubit extends Cubit<QuestionState> {
  QuestionCubit({
    required this.appId,
    required this.config,
    required SectionConfig section,
    required int index,
    required this.watchJourney,
    required this.answers,
    required this.sync,
    required this.language,
    required this.answerMode,
    required this.capture,
    required this.voice,
    required this.keys,
    required this.guide,
    required this.alerts,
  }) : super(
         QuestionState(
           section: section,
           index: index.clamp(0, section.questions.length - 1),
           guideMuted: guide.muted,
         ),
       ) {
    alerts.cancelNudge();
    _subs.add(guide.speaking.listen((v) => emit(state.copyWith(guideSpeaking: v))));
    _subs.add(
      watchJourney(appId).listen((j) {
        if (j == null) return;
        final first = state.journey == null;
        emit(state.copyWith(journey: j));
        if (first) _arrive();
      }),
    );
    _subs.add(capture.events.listen(_onCapture));
    _subs.add(
      voice.failures.listen((f) {
        if (f is InvalidKeyFailure || f is MissingKeyFailure) {
          emit(state.copyWith(effect: QuestionEffect.needKey));
        }
      }),
    );
  }

  final String appId;
  final LoanConfig config;
  final WatchJourney watchJourney;
  final AnswerRepository answers;
  final SyncSectionProgress sync;
  final String Function() language;
  final AnswerMode Function() answerMode;
  final AudioCapture capture;
  final VoiceAnswerCoordinator voice;
  final SpeechKeyStore keys;
  final GuideAudioPlayer guide;
  final ApplicationAlerts alerts;
  final List<StreamSubscription<Object?>> _subs = [];

  Timer? _debounce;
  Timer? _autoStart;

  /// Bumped whenever the borrower moves on, so a late guide clip ending
  /// never opens the mic on the wrong question.
  int _turn = 0;
  (String, String)? _pending;

  /// Question the open mic belongs to.
  QuestionConfig? _recordingFor;

  /// Free text and keypad: saved 700 ms after the borrower stops typing.
  void textChanged(String value) {
    _pending = (state.question.id, value);
    _setError(state.question.id, null);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), flush);
  }

  /// Chips and pickers save at once.
  Future<void> choose(String value) async {
    await flush();
    await _save(state.question.id, value);
  }

  Future<void> flush() async {
    _debounce?.cancel();
    final p = _pending;
    _pending = null;
    if (p != null) await _save(p.$1, p.$2);
  }

  /// Mic button: start listening, or stop and send if already listening.
  Future<void> micTapped() async {
    if (state.listening) return done();
    if (!state.editable) return;
    if (!keys.hasKey) {
      emit(state.copyWith(effect: QuestionEffect.needKey));
      return;
    }
    await flush();
    _turn++;
    _autoStart?.cancel();
    await guide.stop();
    _recordingFor = state.question;
    final started = await capture.start();
    if (!started.isOk) {
      _recordingFor = null;
      emit(state.copyWith(effect: QuestionEffect.micDenied));
    }
  }

  /// Done: stop and send.
  Future<void> done() => capture.stop();

  /// Typing, changing question or leaving discards an open recording and
  /// silences the guide.
  Future<void> cancelListening() async {
    _turn++;
    _autoStart?.cancel();
    await guide.stop();
    await capture.cancel();
  }

  /// Speak mode: the guide reads the question, then the mic opens on a voice
  /// question not answered yet (400 ms after arrival when muted, at once when
  /// the clip is missing).
  /// Only a first visit to an unanswered question speaks and listens by
  /// itself; coming back (Back, Edit, answered) stays quiet — the borrower
  /// can still tap Ask again or the mic.
  void _arrive() {
    final firstVisit = _visited.add(state.question.id);
    if (!firstVisit || state.answer != null) return;
    if (answerMode() == AnswerMode.voice && state.editable) _speakThenListen(pause: _arrivalPause);
  }

  /// Questions already shown on this screen.
  final Set<String> _visited = {};

  /// A breath between landing on a question and the guide speaking.
  static const _arrivalPause = Duration(milliseconds: 700);

  /// Ask again: replays the question even when muted.
  Future<void> askAgain() async {
    await cancelListening();
    await _speakThenListen(force: true);
  }

  Future<void> _speakThenListen({bool force = false, Duration pause = Duration.zero}) async {
    final turn = ++_turn;
    _autoStart?.cancel();
    if (pause > Duration.zero) {
      await Future<void>.delayed(pause);
      // Moved on, typed or tapped the mic during the pause.
      if (turn != _turn || isClosed) return;
    }
    final result = await guide.play(state.question.audioAsset(language()), force: force);
    if (turn != _turn || isClosed) return;
    switch (result) {
      case GuidePlayback.finished || GuidePlayback.missing:
        _listenIfDue();
      case GuidePlayback.muted:
        _autoStart = Timer(const Duration(milliseconds: 400), _listenIfDue);
      case GuidePlayback.interrupted:
        break;
    }
  }

  void _listenIfDue() {
    if (isClosed) return;
    final due = answerMode() == AnswerMode.voice &&
        state.editable &&
        state.answer == null &&
        !state.listening &&
        keys.hasKey;
    if (due) micTapped();
  }

  Future<void> toggleMute() async {
    guide.muted = !guide.muted;
    if (guide.muted) await guide.stop();
    emit(state.copyWith(guideMuted: guide.muted));
  }

  Future<void> retry() async {
    final a = state.answer;
    if (a == null) return;
    if (!keys.hasKey) {
      emit(state.copyWith(effect: QuestionEffect.needKey));
      return;
    }
    await voice.retry(a.id, state.question.voiceMode ?? VoiceMode.translate);
  }

  void _onCapture(CaptureEvent e) {
    switch (e) {
      case CaptureStarted():
        emit(state.copyWith(listening: true));
      case CaptureFinished(:final path):
        final q = _recordingFor;
        _recordingFor = null;
        emit(state.copyWith(listening: false));
        if (q != null) {
          voice.submit(
            appId: appId,
            questionId: q.id,
            tempPath: path,
            mode: q.voiceMode ?? VoiceMode.translate,
          );
        }
      case CaptureCancelled():
        _recordingFor = null;
        emit(state.copyWith(listening: false));
      case CaptureNoSpeech():
        _recordingFor = null;
        emit(state.copyWith(listening: false, effect: QuestionEffect.noSpeech));
    }
  }

  /// Before leaving after the last question: stop the mic and save what was
  /// typed, so the overview sees the final state.
  Future<void> leaveSection() async {
    await cancelListening();
    await flush();
  }

  Future<void> goTo(int index) async {
    await cancelListening();
    await flush();
    if (index >= 0 && index < state.section.questions.length) {
      emit(state.copyWith(index: index));
      _arrive();
    }
  }

  Future<void> _save(String questionId, String raw) async {
    if (!state.editable) return;
    final q = state.section.questions.firstWhere((q) => q.id == questionId);
    final value = raw.trim();
    final existing = state.answerFor(questionId);
    if (value.isEmpty) {
      _setError(questionId, null);
      if (existing?.inputMode == InputMode.typed) {
        await answers.delete(appId, questionId);
        await sync(appId);
      }
      return;
    }
    final error = validateAnswer(q, value);
    _setError(questionId, error);
    if (error != null) return;
    if (existing?.inputMode == InputMode.typed && existing?.value == value) return;
    await answers.saveTyped(appId, questionId, value, language: language());
    await sync(appId);
  }

  void _setError(String questionId, AnswerError? error) {
    if (state.errors[questionId] == error) return;
    final next = Map.of(state.errors);
    if (error == null) {
      next.remove(questionId);
    } else {
      next[questionId] = error;
    }
    emit(state.copyWith(errors: next));
  }

  @override
  Future<void> close() async {
    await cancelListening();
    await alerts.nudgeLater(appId);
    await flush();
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
