import 'package:dial_in/app/app.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the whole app on an in-memory database, phone-sized.
extension PumpDialIn on WidgetTester {
  Future<AppDatabase> pumpDialIn({
    Locale locale = const Locale('en'),
    bool seedDemoBean = true,
  }) async {
    platformDispatcher.localesTestValue = [locale];
    addTearDown(platformDispatcher.clearLocalesTestValue);
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final db = AppDatabase(NativeDatabase.memory(), seedDemoBean: seedDemoBean);
    await pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const DialInApp(),
      ),
    );
    await pumpAndSettle();
    return db;
  }

  /// Unmounts the app (cancelling Drift's stream timers) and closes [db].
  Future<void> disposeDialIn(AppDatabase db) async {
    await pumpWidget(const SizedBox());
    // Drift's stream cleanup timer; then close on the real event loop
    // (closing under fake async never completes).
    await pump(const Duration(seconds: 1));
    await runAsync(db.close);
  }
}
