import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Haptics that are felt on every phone.
///
/// iOS gets the Taptic Engine through [HapticFeedback]. On Android,
/// [HapticFeedback.selectionClick] maps to a "clock tick" that many phones
/// skip, and all of it depends on the touch-feedback setting, so Android
/// gets a short, real vibration instead. The web does nothing.
/// Everything is best effort: a buzz that fails is skipped.
///
/// Only the grinder wheel and the filter guide use it (owner, 2026-12-10),
/// and the settings switch turns it off ([enabled]).
abstract final class Haptics {
  /// Off in settings: nothing buzzes.
  static bool enabled = true;

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// One detent: a click of the grinder wheel.
  ///
  /// A fast flick of the wheel passes many clicks a second; on Android
  /// ticks closer than [_minTickGap] are dropped, so the motor is not
  /// flooded and the wheel keeps spinning smoothly.
  static void tick() {
    if (!enabled) return;
    if (!_android) return _run(HapticFeedback.selectionClick);
    final now = _clock.elapsed;
    if (now - _lastTick < _minTickGap) return;
    _lastTick = now;
    _buzz(ms: 8, amplitude: 110);
  }

  static const _minTickGap = Duration(milliseconds: 25);
  static final _clock = Stopwatch()..start();
  static Duration _lastTick = -_minTickGap;

  /// A firmer press, e.g. the dial's cap clicking in.
  static void press() => !enabled
      ? null
      : _android
      ? _buzz(ms: 22, amplitude: 200)
      : _run(HapticFeedback.mediumImpact);

  /// A cue that should be felt in a hand holding a kettle: the next pour.
  static void cue() => !enabled
      ? null
      : _android
      ? _buzz(ms: 120, amplitude: 255)
      : _run(HapticFeedback.heavyImpact);

  static void _buzz({required int ms, required int amplitude}) => unawaited(
    Vibration.vibrate(duration: ms, amplitude: amplitude).catchError((_) {}),
  );

  static void _run(Future<void> Function() feedback) {
    if (kIsWeb) return;
    unawaited(feedback().catchError((_) {}));
  }
}
