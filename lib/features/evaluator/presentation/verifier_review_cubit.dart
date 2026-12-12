import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../activity/domain/activity.dart';
import '../../journey/domain/entities/answer.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/repositories/answer_repository.dart';
import '../../journey/domain/repositories/application_repository.dart';
import '../../journey/domain/usecases/answer_validator.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/domain/usecases/transition_application.dart';
import '../../session/domain/repositories/user_repository.dart';

enum VerifierNotice { verifyAllFirst, invalidValue, messageRequired, failed, finished }

/// Starting point for the verified value: the translation for free text; for
/// chips the option the borrower clearly named, for amounts the digits they
/// said; otherwise empty so the verifier must choose.
String suggestVerified(QuestionConfig q, Answer a) {
  final said = a.translation ?? '';
  switch (q.inputType) {
    case InputType.voice:
      return said;
    case InputType.chips:
      final options = [...q.options]..sort((x, y) => y.label.en.length.compareTo(x.label.en.length));
      for (final o in options) {
        final pattern = RegExp('\\b${RegExp.escape(o.label.en)}\\b', caseSensitive: false);
        if (pattern.hasMatch(said)) return o.value;
      }
      return '';
    case InputType.keypad:
      final digits = said.replaceAll(RegExp(r'[^0-9]'), '');
      return digits.length == said.replaceAll(RegExp(r'[\s,₹.]|rs|rupees', caseSensitive: false), '').length
          ? digits
          : '';
    case InputType.picker:
      return '';
  }
}

class VerifierState extends Equatable {
  const VerifierState({
    required this.sections,
    this.journey,
    this.borrowerName = '',
    this.current = 0,
    this.drafts = const {},
    this.sendingBack = false,
    this.message = '',
    this.busy = false,
    this.changedSections = const [],
    this.flagged = const {},
    this.notice,
    this.noticeSeq = 0,
  });

  final List<SectionConfig> sections;
  final JourneySnapshot? journey;
  final String borrowerName;
  final int current;

  /// Verified values being edited, by answer id.
  final Map<String, String> drafts;
  final bool sendingBack;
  final String message;
  final bool busy;
  final List<String> changedSections;

  /// Spoken answers left empty or invalid on the last Approve attempt.
  final Set<String> flagged;
  final VerifierNotice? notice;
  final int noticeSeq;

  SectionConfig get section => sections[current];
  SectionStatus statusOf(String id) => journey?.statusOf(id) ?? SectionStatus.complete;
  bool reviewed(String id) =>
      statusOf(id) == SectionStatus.approved || statusOf(id) == SectionStatus.sentBack;
  bool get allReviewed => sections.every((s) => reviewed(s.id));
  bool get anySentBack => sections.any((s) => statusOf(s.id) == SectionStatus.sentBack);

  /// What the verified value field shows for a spoken answer.
  String draftFor(QuestionConfig q, Answer a) => drafts[a.id] ?? a.verifiedValue ?? suggestVerified(q, a);

  VerifierState copyWith({
    JourneySnapshot? journey,
    String? borrowerName,
    int? current,
    Map<String, String>? drafts,
    bool? sendingBack,
    String? message,
    bool? busy,
    List<String>? changedSections,
    Set<String>? flagged,
    VerifierNotice? notice,
  }) => VerifierState(
    sections: sections,
    journey: journey ?? this.journey,
    borrowerName: borrowerName ?? this.borrowerName,
    current: current ?? this.current,
    drafts: drafts ?? this.drafts,
    sendingBack: sendingBack ?? this.sendingBack,
    message: message ?? this.message,
    busy: busy ?? this.busy,
    changedSections: changedSections ?? this.changedSections,
    flagged: flagged ?? this.flagged,
    notice: notice ?? this.notice,
    noticeSeq: notice == null ? noticeSeq : noticeSeq + 1,
  );

  @override
  List<Object?> get props => [
    journey?.app, journey?.sections, journey?.answers, journey?.documents, borrowerName,
    current, drafts, sendingBack, message, busy, changedSections, flagged, noticeSeq,
  ];
}

/// Verifier goes section by section: verified values, approve or send back.
class VerifierReviewCubit extends Cubit<VerifierState> {
  VerifierReviewCubit({
    required this.appId,
    required LoanConfig config,
    required WatchJourney watchJourney,
    required UserRepository users,
    required ActivityRepository activity,
    required this.apps,
    required this.answers,
    required this.transition,
  }) : super(VerifierState(sections: config.reviewableSections)) {
    _sub = watchJourney(appId).listen((j) {
      if (j == null) return;
      final first = state.journey == null;
      emit(state.copyWith(journey: j));
      if (first) _start(j, users, activity);
    });
  }

  final String appId;
  final ApplicationRepository apps;
  final AnswerRepository answers;
  final TransitionApplication transition;
  late final StreamSubscription<JourneySnapshot?> _sub;

  Future<void> _start(JourneySnapshot j, UserRepository users, ActivityRepository activity) async {
    final user = await users.findById(j.app.userId);
    final events = await activity.watch(appId).first;
    final entry = events
        .where((e) => e.type == ActivityType.submitted || e.type == ActivityType.resubmitted)
        .firstOrNull;
    final changed = entry?.type == ActivityType.resubmitted
        ? ((entry!.payload['sections'] as List?) ?? const []).cast<String>()
        : const <String>[];
    final firstOpen = state.sections.indexWhere((s) => !state.reviewed(s.id));
    if (isClosed) return;
    emit(
      state.copyWith(
        borrowerName: user?.fullName ?? '',
        changedSections: changed,
        current: firstOpen < 0 ? 0 : firstOpen,
      ),
    );
  }

  void select(int index) =>
      emit(state.copyWith(current: index, sendingBack: false, message: '', flagged: const {}));

  void draftChanged(String answerId, String value) => emit(
    state.copyWith(drafts: {...state.drafts, answerId: value}, flagged: {...state.flagged}..remove(answerId)),
  );

  void toggleSendBack() => emit(state.copyWith(sendingBack: !state.sendingBack, message: ''));

  void messageChanged(String value) => emit(state.copyWith(message: value));

  List<(QuestionConfig, Answer)> _spokenIn(SectionConfig s) => [
    for (final q in s.questions)
      if (state.journey?.answer(q.id) case final a? when a.isVoice && a.isDone) (q, a),
  ];

  Future<void> approve() async {
    final section = state.section;
    final spoken = _spokenIn(section);
    final empty = {
      for (final (q, a) in spoken)
        if (state.draftFor(q, a).trim().isEmpty) a.id,
    };
    if (empty.isNotEmpty) {
      emit(state.copyWith(flagged: empty, notice: VerifierNotice.verifyAllFirst));
      return;
    }
    final invalid = {
      for (final (q, a) in spoken)
        if (q.inputType != InputType.voice && validateAnswer(q, state.draftFor(q, a)) != null) a.id,
    };
    if (invalid.isNotEmpty) {
      emit(state.copyWith(flagged: invalid, notice: VerifierNotice.invalidValue));
      return;
    }
    emit(state.copyWith(busy: true));
    for (final (q, a) in spoken) {
      final value = state.draftFor(q, a).trim();
      if (value != a.verifiedValue) await answers.setVerified(a.id, value, 'verifier');
    }
    final result = await apps.updateSections(
      appId,
      [SectionChange(section.id, SectionStatus.approved)],
      actor: Actor.verifier,
      event: ActivityType.sectionReviewed,
      payload: {'sectionId': section.id, 'status': SectionStatus.approved.wire},
    );
    _afterDecision(result.isOk);
  }

  Future<void> sendBack() async {
    final message = state.message.trim();
    if (message.isEmpty) {
      emit(state.copyWith(notice: VerifierNotice.messageRequired));
      return;
    }
    emit(state.copyWith(busy: true));
    final result = await apps.updateSections(
      appId,
      [SectionChange(state.section.id, SectionStatus.sentBack, message: message)],
      actor: Actor.verifier,
      event: ActivityType.sectionReviewed,
      payload: {'sectionId': state.section.id, 'status': SectionStatus.sentBack.wire},
    );
    _afterDecision(result.isOk);
  }

  /// Moves to the next section still to review (after the watch catches up).
  void _afterDecision(bool ok) {
    if (!ok) {
      emit(state.copyWith(busy: false, notice: VerifierNotice.failed));
      return;
    }
    final reviewedNow = state.section.id;
    final next = state.sections.indexWhere((s) => s.id != reviewedNow && !state.reviewed(s.id));
    emit(state.copyWith(busy: false, sendingBack: false, message: '', current: next < 0 ? state.current : next));
  }

  /// Any section sent back -> needs_correction, else -> verified.
  Future<void> finish() async {
    emit(state.copyWith(busy: true));
    final to = state.anySentBack ? AppStatus.needsCorrection : AppStatus.verified;
    final result = await transition(appId, to, Actor.verifier);
    emit(
      state.copyWith(
        busy: false,
        notice: result.isOk ? VerifierNotice.finished : VerifierNotice.verifyAllFirst,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
