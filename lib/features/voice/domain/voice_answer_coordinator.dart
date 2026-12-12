import 'dart:async';

import '../../../core/error/failure.dart';
import '../../journey/domain/entities/answer.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/repositories/answer_repository.dart';
import '../../journey/domain/usecases/sync_section_progress.dart';
import 'voice.dart';

/// Singleton. Takes a finished clip, writes the answer row, calls Sarvam and
/// writes the result. Runs outside the screen, so the borrower can move on.
class VoiceAnswerCoordinator {
  VoiceAnswerCoordinator(this._answers, this._stt, this._files, this._sync);

  final AnswerRepository _answers;
  final SpeechToText _stt;
  final AudioFileStore _files;
  final SyncSectionProgress _sync;
  final _failures = StreamController<AppFailure>.broadcast();

  /// Failures the screen should react to (e.g. an invalid key).
  Stream<AppFailure> get failures => _failures.stream;

  Future<void> submit({
    required String appId,
    required String questionId,
    required String tempPath,
    required VoiceMode mode,
  }) async {
    final answerId = await _answers.answerIdFor(appId, questionId);
    final path = await _files.keep(tempPath, answerId);
    final started = await _answers.startVoice(answerId, appId, questionId, path);
    if (!started.isOk) return;
    await _sync(appId);
    unawaited(_process(answerId, appId, path, mode));
  }

  /// failed -> uploading: re-sends the stored clip.
  Future<void> retry(String answerId, VoiceMode mode) async {
    final a = await _answers.getById(answerId);
    final path = a?.audioPath;
    if (a == null || path == null) return;
    await _answers.updateVoice(answerId, const VoicePatch(status: ProcessingStatus.uploading));
    unawaited(_process(answerId, a.applicationId, path, mode));
  }

  Future<void> _process(String answerId, String appId, String path, VoiceMode mode) async {
    await _answers.updateVoice(answerId, const VoicePatch(status: ProcessingStatus.processing));
    final result = await _stt.understand(path, mode);
    // A newer clip or a typed answer replaced this one meanwhile: drop it.
    final current = await _answers.getById(answerId);
    if (current == null || !current.isVoice || current.audioPath != path) return;
    final patch = result.fold(
      (f) {
        _failures.add(f);
        return VoicePatch(status: ProcessingStatus.failed, errorMessage: voiceErrorCode(f));
      },
      (s) => VoicePatch(
        status: ProcessingStatus.done,
        transcript: s.transcript,
        translation: s.translation,
        answerLanguage: s.languageCode,
      ),
    );
    await _answers.updateVoice(answerId, patch);
    await _sync(appId);
  }
}
