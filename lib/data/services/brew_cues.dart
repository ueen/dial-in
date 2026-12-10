import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:dial_in/core/haptics.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

part 'brew_cues.g.dart';

/// How the filter guide marks a new step: a chime and a buzz, only a buzz
/// (the default) or nothing.
enum CueMode { chimes, vibrate, silent }

/// What the filter guide does besides drawing: a cue at each step (see
/// [CueMode]), and keeping the screen on while it runs (CLAUDE.md §6.2).
/// Behind an interface so tests can swap it.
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
  DeviceBrewCues(this._mode);

  final CueMode Function() _mode;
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

  void _cue(String sound) {
    switch (_mode()) {
      case CueMode.chimes:
        Haptics.cue();
        _play(sound);
      case CueMode.vibrate:
        Haptics.cue();
      case CueMode.silent:
        break;
    }
  }

  @override
  void step() => _cue('sounds/step.wav');

  @override
  void done() => _cue('sounds/done.wav');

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

/// The guide's [CueMode], switched in its app bar. Vibrate by default; it
/// lasts while the app runs.
@Riverpod(keepAlive: true)
class CueModeSetting extends _$CueModeSetting {
  @override
  CueMode build() => CueMode.vibrate;

  /// Chimes → vibrate → silent → chimes.
  void next() => state = CueMode.values[(state.index + 1) % 3];
}

@Riverpod(keepAlive: true)
BrewCues brewCues(Ref ref) {
  final cues = DeviceBrewCues(() => ref.read(cueModeSettingProvider));
  ref.onDispose(() => unawaited(cues.dispose()));
  return cues;
}
