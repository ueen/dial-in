import 'package:dial_in/app/app.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.open();
  final context = await loadWorkContext(DriftSettingsRepository(db));
  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        initialWorkContextProvider.overrideWithValue(context),
      ],
      child: const DialInApp(),
    ),
  );
}
