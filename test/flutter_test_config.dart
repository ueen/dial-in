import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:drift/drift.dart';

/// Goldens: the CI variant (text obscured, committed) runs everywhere; the
/// platform variant (real text) runs only on macOS and is gitignored.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Each test opens its own in-memory database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: DialInTheme.light(),
      platformGoldensConfig: PlatformGoldensConfig(
        enabled: !Platform.environment.containsKey('CI'),
      ),
    ),
    run: testMain,
  );
}
