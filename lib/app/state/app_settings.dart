import 'dart:async';

import 'package:dial_in/core/haptics.dart';
import 'package:dial_in/data/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_settings.g.dart';

/// Whether the grinder and the filter guide buzz. On by default;
/// remembered across starts. Drives [Haptics.enabled].
@Riverpod(keepAlive: true)
class HapticsOn extends _$HapticsOn {
  static const _key = 'haptics_on';

  @override
  bool build() {
    unawaited(_load());
    Haptics.enabled = true;
    return true;
  }

  Future<void> _load() async {
    final raw = await ref.read(settingsRepositoryProvider).read(_key);
    if (ref.mounted && raw == 'false') _apply(on: false);
  }

  void set({required bool on}) {
    if (on == state) return;
    _apply(on: on);
    unawaited(ref.read(settingsRepositoryProvider).write(_key, '$on'));
  }

  void _apply({required bool on}) {
    Haptics.enabled = on;
    state = on;
  }
}

/// Whether Brew (and a shot in Taste & Fix) guesses the grind for a new
/// dose or ratio (docs/adr/0009). On by default; remembered across starts.
@Riverpod(keepAlive: true)
class GrindGuessOn extends _$GrindGuessOn {
  static const _key = 'grind_guess_on';

  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    final raw = await ref.read(settingsRepositoryProvider).read(_key);
    if (ref.mounted && raw == 'false') state = false;
  }

  void set({required bool on}) {
    if (on == state) return;
    state = on;
    unawaited(ref.read(settingsRepositoryProvider).write(_key, '$on'));
  }
}
