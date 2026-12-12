import '../../../core/error/failure.dart';
import '../../journey/domain/entities/loan_config.dart';

/// Holds the Sarvam key at runtime. Never written to SQLite, assets or code.
abstract class SpeechKeyStore {
  String? get key;
  bool get hasKey;

  /// The key is also kept in secure storage across app restarts.
  bool get remembered;

  /// Loads a remembered key at startup.
  Future<void> restore();
  Future<void> set(String key, {required bool remember});

  /// Forgets the key everywhere.
  Future<void> clear();
}

class SpeechResult {
  const SpeechResult({
    required this.transcript,
    required this.translation,
    required this.languageCode,
  });

  /// Original language text.
  final String transcript;

  /// English translation, or transliteration for name questions.
  final String translation;

  /// Detected language, e.g. `hi-IN`.
  final String? languageCode;
}

abstract class SpeechToText {
  /// Two parallel calls per clip: transcribe, and translate / translit.
  Future<Result<SpeechResult>> understand(String wavPath, VoiceMode mode);

  /// Sends one second of silence: Ok when Sarvam accepts [key],
  /// [InvalidKeyFailure] when it refuses it, another failure otherwise.
  Future<Result<void>> validate(String key);
}

sealed class CaptureEvent {
  const CaptureEvent();
}

class CaptureStarted extends CaptureEvent {
  const CaptureStarted();
}

/// Recording stopped by Done or the 25 s cap; the clip is ready to send.
class CaptureFinished extends CaptureEvent {
  const CaptureFinished(this.path);
  final String path;
}

/// Recording discarded: nothing is sent.
class CaptureCancelled extends CaptureEvent {
  const CaptureCancelled();
}

/// Nobody spoke before the timeout; the clip was deleted and nothing is sent.
class CaptureNoSpeech extends CaptureEvent {
  const CaptureNoSpeech();
}

abstract class AudioCapture {
  Stream<CaptureEvent> get events;
  bool get isRecording;

  /// WAV, 16 kHz, mono. Fails with [PermissionFailure] without mic access.
  Future<Result<void>> start();

  /// Stop and keep the clip.
  Future<void> stop();

  /// Stop and delete the clip.
  Future<void> cancel();
}

abstract class AudioFileStore {
  /// Moves a finished clip to `<appDocs>/audio/<answerId>.wav`.
  Future<String> keep(String tempPath, String answerId);
}

/// Stored in `answers.error_message`; the UI maps it to a message.
String voiceErrorCode(AppFailure f) => switch (f) {
  MissingKeyFailure() => 'missing_key',
  InvalidKeyFailure() => 'invalid_key',
  RateLimitedFailure() => 'rate_limited',
  BadAudioFailure() => 'bad_audio',
  NoSpeechFailure() => 'no_speech',
  _ => 'network',
};
