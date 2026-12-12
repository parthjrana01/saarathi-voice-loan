import 'dart:async';

import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

enum GuidePlayback { finished, interrupted, muted, missing }

/// Plays the guide's question audio from `assets/audio/<lang>/<id>.mp3`.
/// Mute lasts for the app session. Missing files are skipped silently.
class GuideAudioPlayer {
  final _player = AudioPlayer();
  final _speaking = StreamController<bool>.broadcast();
  Set<String> _available = const {};
  int _run = 0;
  bool muted = false;

  /// Reads the asset manifest once so missing clips cost nothing.
  Future<void> load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    _available = manifest.listAssets().where((a) => a.startsWith('assets/audio/')).toSet();
  }

  Stream<bool> get speaking => _speaking.stream;

  bool has(String asset) => _available.contains(asset);

  /// Completes when the clip ends ([GuidePlayback.finished]) or is stopped.
  /// [force] plays even when muted (Ask again).
  Future<GuidePlayback> play(String asset, {bool force = false}) async {
    await stop();
    if (muted && !force) return GuidePlayback.muted;
    if (!has(asset)) return GuidePlayback.missing;
    final run = _run;
    try {
      await _player.setAsset(asset);
      if (run != _run) return GuidePlayback.interrupted;
      _speaking.add(true);
      await _player.play();
    } catch (_) {
      return GuidePlayback.missing;
    } finally {
      if (run == _run) _speaking.add(false);
    }
    final finished = run == _run && _player.processingState == ProcessingState.completed;
    return finished ? GuidePlayback.finished : GuidePlayback.interrupted;
  }

  Future<void> stop() async {
    _run++;
    _speaking.add(false);
    await _player.stop();
  }
}
