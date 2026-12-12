import 'dart:math' as math;

enum SilenceVerdict { keepListening, stopAndSend, discardNoSpeech }

/// Decides when to stop listening from the mic level (dBFS, every ~100 ms).
/// Tuned on a real phone; adjust if the room or mic differs.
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

  double _noiseSum = 0;
  int _noiseSamples = 0;
  double? _threshold;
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
      _noiseSum += db;
      _noiseSamples++;
      return SilenceVerdict.keepListening;
    }
    final threshold = _threshold ??= math.max(
      _noiseSamples == 0 ? minThresholdDb : _noiseSum / _noiseSamples + marginDb,
      minThresholdDb,
    );

    final loud = db > (_speaking ? threshold + endHysteresisDb : threshold);
    if (loud) {
      _aboveRun += dt;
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
        }
      }
    }
    if (!_speaking && atMs >= noSpeechTimeoutMs) return SilenceVerdict.discardNoSpeech;
    return SilenceVerdict.keepListening;
  }
}
