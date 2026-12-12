import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/clock.dart';
import '../domain/silence_detector.dart';
import '../domain/voice.dart';

/// Wraps `record`: WAV 16 kHz mono. Stops by itself on silence (see
/// [SilenceDetector]), on Done, or at the 25 s cap.
class RecordAudioCapture implements AudioCapture {
  static const maxRecord = Duration(milliseconds: 25000);
  static const _levelEvery = Duration(milliseconds: 100);

  final _recorder = AudioRecorder();
  final _events = StreamController<CaptureEvent>.broadcast();
  Timer? _cap;
  StreamSubscription<Amplitude>? _levels;
  bool _recording = false;

  @override
  Stream<CaptureEvent> get events => _events.stream;

  @override
  bool get isRecording => _recording;

  @override
  Future<Result<void>> start() async {
    if (_recording) return const Ok(null);
    if (!await _recorder.hasPermission()) {
      return const Err(PermissionFailure('Microphone permission denied'));
    }
    try {
      final dir = await getTemporaryDirectory();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1),
        path: p.join(dir.path, 'clip_${nowMs()}.wav'),
      );
    } catch (e) {
      return Err(PermissionFailure(e.toString()));
    }
    _recording = true;
    _cap = Timer(maxRecord, stop);
    _watchSilence();
    _events.add(const CaptureStarted());
    return const Ok(null);
  }

  void _watchSilence() {
    final detector = SilenceDetector();
    final clock = Stopwatch()..start();
    _levels = _recorder.onAmplitudeChanged(_levelEvery).listen((a) {
      switch (detector.add(a.current, clock.elapsedMilliseconds)) {
        case SilenceVerdict.stopAndSend:
          stop();
        case SilenceVerdict.discardNoSpeech:
          _discard(const CaptureNoSpeech());
        case SilenceVerdict.keepListening:
          break;
      }
    });
  }

  @override
  Future<void> stop() async {
    if (!_recording) return;
    _recording = false;
    _release();
    final path = await _recorder.stop();
    _events.add(path == null ? const CaptureCancelled() : CaptureFinished(path));
  }

  @override
  Future<void> cancel() => _discard(const CaptureCancelled());

  /// Stops and deletes the clip.
  Future<void> _discard(CaptureEvent event) async {
    if (!_recording) return;
    _recording = false;
    _release();
    await _recorder.cancel();
    _events.add(event);
  }

  void _release() {
    _cap?.cancel();
    _levels?.cancel();
    _levels = null;
  }
}
