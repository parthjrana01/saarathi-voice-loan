import 'dart:math' as math;

enum SilenceVerdict { keepListening, stopAndSend, discardNoSpeech }

/// Decides when to stop listening from the mic level (dBFS, every ~100 ms).
///
/// Speech starts when the level stays above the room's noise floor plus a
/// margin. It ends after [silenceStopMs] of quiet, where quiet means either
/// below that threshold or well below the speaker's own recent level, so a
/// mis-measured room (noisy emulator, fan) still lets the answer finish.
class SilenceDetector {
  static const calibrationMs = 500;
  static const speechStartMs = 200;
  static const silenceStopMs = 1000;
  static const noSpeechTimeoutMs = 7000;
  static const minSpeechMs = 400;
  static const marginDb = 12.0;
  static const minThresholdDb = -45.0;

  /// Once speech has started, a level this close above the threshold still
  /// counts as quiet, so room noise after the answer doesn't keep it open.
  static const endHysteresisDb = 3.0;

  /// A level this far below the speaker's recent loud level counts as quiet.
  static const dropFromSpeechDb = 15.0;

  /// Below this, a sample is a recorder warm-up or dropout, not a real level.
  static const _validDb = -90.0;

  final _calibration = <double>[];
  double? _threshold;
  double? _speechLevel;
  int? _lastMs;
  int _aboveRun = 0;
  int _belowRun = 0;
  int _speechMs = 0;
  bool _speaking = false;

  /// [level] in dBFS; [atMs] since recording started.
  SilenceVerdict add(double level, int atMs) {
    final db = level.isFinite ? level : -160.0;
    final dt = atMs - (_lastMs ?? atMs);
    _lastMs = atMs;

    if (atMs < calibrationMs) {
      if (db > _validDb) _calibration.add(db);
      return SilenceVerdict.keepListening;
    }
    final threshold = _threshold ??= _measureThreshold();

    if (_isLoud(db, threshold)) {
      _aboveRun += dt;
      _trackSpeechLevel(db);
      if (_speaking) {
        _speechMs += dt;
        // Only sustained sound means they're talking again; a click or a
        // single noisy sample doesn't restart the silence count.
        if (_aboveRun >= speechStartMs) _belowRun = 0;
      } else if (_aboveRun >= speechStartMs) {
        _speaking = true;
        _speechMs = _aboveRun;
      }
    } else {
      _aboveRun = 0;
      if (_speaking) {
        _belowRun += dt;
        if (_belowRun >= silenceStopMs) {
          if (_speechMs >= minSpeechMs) return SilenceVerdict.stopAndSend;
          // Too short to be an answer (a cough, a click): keep waiting.
          _speaking = false;
          _speechMs = 0;
          _belowRun = 0;
          _speechLevel = null;
        }
      }
    }
    if (!_speaking && atMs >= noSpeechTimeoutMs) return SilenceVerdict.discardNoSpeech;
    return SilenceVerdict.keepListening;
  }

  /// The median ignores warm-up dropouts and a stray loud sample alike.
  double _measureThreshold() {
    if (_calibration.isEmpty) return minThresholdDb;
    final sorted = [..._calibration]..sort();
    final noise = sorted[sorted.length ~/ 2];
    return math.max(noise + marginDb, minThresholdDb);
  }

  bool _isLoud(double db, double threshold) {
    if (db <= _validDb) return false;
    if (!_speaking) return db > threshold;
    final speech = _speechLevel;
    if (speech != null && db < speech - dropFromSpeechDb) return false;
    return db > threshold + endHysteresisDb;
  }

  /// Follows peaks quickly and falls slowly, so it sits near the speaker's
  /// voice level rather than the average of voice and pauses.
  void _trackSpeechLevel(double db) {
    final current = _speechLevel ?? db;
    final rate = db > current ? 0.5 : 0.05;
    _speechLevel = current + rate * (db - current);
  }
}
