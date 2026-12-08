import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Goldens: the CI variant (text obscured, committed) runs everywhere; the
/// platform variant (real text) runs only on macOS and is gitignored.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Each test opens its own in-memory database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final isCi = Platform.environment.containsKey('CI');
  // The goldens are made on macOS; Linux antialiases edges and gradients a
  // little differently, so CI accepts a small share of differing pixels.
  final base = goldenFileComparator;
  if (isCi && base is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(
      base.basedir.resolve('golden_test.dart'),
      tolerance: 0.025,
    );
  }
  return AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: DialInTheme.light(),
      platformGoldensConfig: PlatformGoldensConfig(enabled: !isCi),
    ),
    run: testMain,
  );
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile, {required this.tolerance});

  /// The largest share of differing pixels (0–1) that still passes.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      if (!result.passed) {
        debugPrint(
          'Golden $golden: ${(result.diffPercent * 100).toStringAsFixed(2)}% '
          'differs, within the CI tolerance.',
        );
      }
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
