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
abstract final class Haptics {
  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// One detent: a click of the grinder wheel, a stepper step, a tab.
  ///
  /// A fast flick of the wheel passes many clicks a second; on Android
  /// ticks closer than [_minTickGap] are dropped, so the motor is not
  /// flooded and the wheel keeps spinning smoothly.
  static void tick() {
    if (!_android) return _run(HapticFeedback.selectionClick);
    final now = _clock.elapsed;
    if (now - _lastTick < _minTickGap) return;
    _lastTick = now;
    _buzz(ms: 8, amplitude: 110);
  }

  static const _minTickGap = Duration(milliseconds: 25);
  static final _clock = Stopwatch()..start();
  static Duration _lastTick = -_minTickGap;

  /// A button press.
  static void tap() => _android
      ? _buzz(ms: 12, amplitude: 140)
      : _run(HapticFeedback.lightImpact);

  /// A firmer press, e.g. the dial's cap clicking in.
  static void press() => _android
      ? _buzz(ms: 22, amplitude: 200)
      : _run(HapticFeedback.mediumImpact);

  /// A cue that should be felt in a hand holding a kettle: the next pour.
  static void cue() => _android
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
