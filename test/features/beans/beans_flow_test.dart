import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/data/services/photo_picker.dart';
import 'package:dial_in/features/beans/bean_editor_sheet.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_dial_in.dart';

void main() {
  Future<void> openBeans(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
    await tester.pumpAndSettle();
  }

  Future<void> addPhotoFrom(WidgetTester tester, String source) async {
    await tester.tap(find.bySemanticsLabel('Add a photo (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(source));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('new bean with photo and title lands on Brew, selected', (
    tester,
  ) async {
    final picker = FakePhotoPicker();
    final db = await tester.pumpDialIn(withBean: false, photoPicker: picker);
    await openBeans(tester);
    await tapText(tester, 'New bean');
    expect(find.byType(BeanEditorSheet), findsOneWidget);

    await addPhotoFrom(tester, 'Photos');
    expect(picker.picked, [PhotoSource.gallery]);
    expect(find.bySemanticsLabel('Remove photo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Kenya Nyeri');
    await tapText(tester, 'Save');

    expect(find.text('Finish'), findsOneWidget); // on Brew
    expect(
      find.descendant(
        of: find.byType(BeanBar),
        matching: find.text('Kenya Nyeri'),
      ),
      findsOneWidget,
    );
    final saved = await tester.runAsync(
      () => DriftBeanRepository(db).watchAll().first,
    );
    expect(saved!.single.title, 'Kenya Nyeri');
    expect(saved.single.hasPhoto, isTrue);
    final photo = await tester.runAsync(
      () => DriftBeanRepository(db).watchPhoto(saved.single.id).first,
    );
    expect(photo, testPhoto);
    await tester.disposeDialIn(db);
  });

  testWidgets('a cancelled pick changes nothing', (tester) async {
    final picker = FakePhotoPicker()..cancel = true;
    final db = await tester.pumpDialIn(withBean: false, photoPicker: picker);
    await openBeans(tester);
    await tapText(tester, 'New bean');
    await addPhotoFrom(tester, 'Camera');
    expect(picker.picked, [PhotoSource.camera]);
    expect(find.bySemanticsLabel('Remove photo'), findsNothing);
    await tester.disposeDialIn(db);
  });

  testWidgets('editing a bean keeps you on Beans with the new title', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await openBeans(tester);
    await tester.tap(find.byTooltip('Edit bean'));
    await tester.pumpAndSettle();
    expect(find.text('Edit bean'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(BeanEditorSheet),
        matching: find.text(testBean),
      ),
      findsOneWidget,
      reason: 'in the title field',
    );

    await tester.enterText(find.byType(TextField), 'Guji Natural');
    await tapText(tester, 'Save');
    expect(find.byType(BeansScreen), findsOneWidget);
    expect(find.text('Guji Natural'), findsOneWidget);
    expect(find.text(testBean), findsNothing);
    await tester.disposeDialIn(db);
  });

  testWidgets('deleting a bean asks first', (tester) async {
    final db = await tester.pumpDialIn();
    await openBeans(tester);
    await tester.tap(find.byTooltip('Edit bean'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete $testBean?'), findsOneWidget);

    await tapText(tester, 'Cancel');
    expect(find.byType(BeanEditorSheet), findsOneWidget);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete');
    expect(find.byType(BeansScreen), findsOneWidget);
    expect(find.text('No beans yet'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Grind without beans: add one, then back on Grind', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withBean: false);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Grinding needs beans'), findsOneWidget);

    await tapText(tester, 'New bean');
    await tapText(tester, 'Save');
    expect(find.byType(GrindScreen), findsOneWidget);
    expect(find.text('Bean #1'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('"New bean" in the picker selects the new bean', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.byType(BeanBar));
    await tester.pumpAndSettle();
    await tapText(tester, 'New bean');
    expect(find.byType(BeanEditorSheet), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Colombia');
    await tapText(tester, 'Save');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BeanBar),
        matching: find.text('Colombia'),
      ),
      findsOneWidget,
    );
    await tester.disposeDialIn(db);
  });

  testWidgets('"Without beans" clears the pick and opens Brew', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await openBeans(tester);
    await tester.tap(find.byKey(const ValueKey('bean-none')));
    await tester.pumpAndSettle();
    expect(find.text('Finish'), findsOneWidget); // on Brew
    expect(
      find.descendant(
        of: find.byType(BeanBar),
        matching: find.text('Without beans'),
      ),
      findsOneWidget,
    );
    await tester.disposeDialIn(db);
  });
}
