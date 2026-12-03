import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

part 'brew_cues.g.dart';

/// What the filter guide does besides drawing: a chime and a buzz at each
/// step, and keeping the screen on while it runs (CLAUDE.md §6.2). Behind
/// an interface so tests (and silent mode later) can swap it.
abstract interface class BrewCues {
  /// A new step starts.
  void step();

  /// The brew is done.
  void done();

  /// Keeps the screen on while [on].
  void keepAwake({required bool on});
}

/// [BrewCues] with bundled chimes, the platform's haptics and
/// `wakelock_plus`. Everything is best effort: a cue that fails is skipped.
class DeviceBrewCues implements BrewCues {
  AudioPlayer? _player;

  AudioPlayer get _audio =>
      _player ??= AudioPlayer()..setReleaseMode(ReleaseMode.stop).ignore();

  void _play(String asset) {
    unawaited(
      _audio
          .stop()
          .then((_) => _audio.play(AssetSource(asset)))
          .catchError((Object e) => debugPrint('Chime failed: $e')),
    );
  }

  @override
  void step() {
    unawaited(HapticFeedback.heavyImpact());
    _play('sounds/step.wav');
  }

  @override
  void done() {
    unawaited(HapticFeedback.heavyImpact());
    _play('sounds/done.wav');
  }

  @override
  void keepAwake({required bool on}) {
    unawaited(
      WakelockPlus.toggle(
        enable: on,
      ).catchError((Object e) => debugPrint('Wakelock failed: $e')),
    );
  }

  Future<void> dispose() async => _player?.dispose();
}

@Riverpod(keepAlive: true)
BrewCues brewCues(Ref ref) {
  final cues = DeviceBrewCues();
  ref.onDispose(() => unawaited(cues.dispose()));
  return cues;
}
