import 'dart:convert';

import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/features/settings/settings_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_dial_in.dart';

void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSheet), findsOneWidget);
  }

  Future<void> tapSlowly(WidgetTester tester, String text) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(text));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('export, then import it back after a "Sure?"', (tester) async {
    final files = FakeBackupFiles();
    final db = await tester.pumpDialIn(backupFiles: files);
    await openSettings(tester);
    await tapSlowly(tester, 'Export backup');
    final backup = files.saved.values.single;
    expect(
      jsonDecode(utf8.decode(backup)),
      containsPair('format', 'dial-in-backup'),
    );

    // A bean added after the export goes away with the import.
    await tester.runAsync(
      () => DriftBeanRepository(db).delete(1),
    );
    files.next = backup;
    await tapSlowly(tester, 'Import backup');
    expect(find.text('Sure?'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(ChunkyButton, 'Import'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSheet), findsNothing);
    expect(find.text('Backup imported'), findsOneWidget);
    final beans = await tester.runAsync(
      () => DriftBeanRepository(db).watchAll().first,
    );
    expect(beans!.single.title, testBean);
    await tester.disposeDialIn(db);
  });

  testWidgets('reset data clears just the picked screen', (tester) async {
    final db = await tester.pumpDialIn();
    await openSettings(tester);
    await tester.tap(find.text('Reset data'));
    await tester.pumpAndSettle();
    expect(find.textContaining('the switches above stay'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Beans'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Brews stay, without a bean'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(ChunkyButton, 'Reset'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Data reset'), findsOneWidget);
    final beans = await tester.runAsync(
      () => DriftBeanRepository(db).watchAll().first,
    );
    expect(beans, isEmpty);
    await tester.disposeDialIn(db);
  });

  testWidgets('a file that is no backup changes nothing', (tester) async {
    final files = FakeBackupFiles()..next = utf8.encode('{"hello": 1}');
    final db = await tester.pumpDialIn(backupFiles: files);
    await openSettings(tester);
    await tapSlowly(tester, 'Import backup');
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(ChunkyButton, 'Import'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text("That's not a Dialyn Brew backup."), findsOneWidget);
    final beans = await tester.runAsync(
      () => DriftBeanRepository(db).watchAll().first,
    );
    expect(beans, hasLength(1));
    await tester.disposeDialIn(db);
  });

  testWidgets('vibration can be switched off', (tester) async {
    final db = await tester.pumpDialIn();
    await openSettings(tester);
    final vibration = find.byType(Switch).first;
    expect(tester.widget<Switch>(vibration).value, isTrue);
    await tester.tap(vibration);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(vibration).value, isFalse);
    await tester.disposeDialIn(db);
  });
}
