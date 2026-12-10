import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/features/beans/bean_editor_sheet.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/beans/photo/bean_camera_screen.dart';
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

  Future<void> openCamera(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Add a photo (optional)'));
    await tester.pumpAndSettle();
    expect(find.byType(BeanCameraScreen), findsOneWidget);
  }

  /// Taps [label] on the camera screen; the photo decodes for real.
  Future<void> cameraTap(WidgetTester tester, String label) async {
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip(label));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  Future<void> addBean(WidgetTester tester) async {
    await tester.tap(find.byTooltip('New bean'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('new bean with photo and title lands on Brew, selected', (
    tester,
  ) async {
    final camera = FakeLiveCamera();
    final db = await tester.pumpDialIn(withBean: false, camera: camera);
    await openBeans(tester);
    await addBean(tester);
    expect(find.byType(BeanEditorSheet), findsOneWidget);

    await openCamera(tester);
    expect(camera.isOpen, isTrue);
    await cameraTap(tester, 'Take photo');
    expect(camera.shots, 1);
    expect(camera.isOpen, isFalse); // let go while framing
    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();
    expect(find.byType(BeanCameraScreen), findsNothing);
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

  testWidgets('retake goes back to the live camera; close keeps nothing', (
    tester,
  ) async {
    final camera = FakeLiveCamera();
    final db = await tester.pumpDialIn(withBean: false, camera: camera);
    await openBeans(tester);
    await addBean(tester);
    await openCamera(tester);
    await cameraTap(tester, 'Take photo');
    expect(find.text('Use photo'), findsOneWidget);
    await cameraTap(tester, 'Retake');
    expect(find.text('Use photo'), findsNothing);
    expect(camera.isOpen, isTrue);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(BeanCameraScreen), findsNothing);
    expect(find.bySemanticsLabel('Remove photo'), findsNothing);
    await tester.disposeDialIn(db);
  });

  testWidgets('without a camera, a photo comes from the gallery', (
    tester,
  ) async {
    final picker = FakePhotoPicker();
    final db = await tester.pumpDialIn(
      withBean: false,
      photoPicker: picker,
      camera: FakeLiveCamera(available: false),
    );
    await openBeans(tester);
    await addBean(tester);
    await openCamera(tester);
    expect(find.text('No camera here. Pick one from your photos.'), findsOne);
    await cameraTap(tester, 'Photos');
    expect(picker.picks, 1);
    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Remove photo'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('a cancelled gallery pick stays on the camera', (tester) async {
    final picker = FakePhotoPicker()..cancel = true;
    final db = await tester.pumpDialIn(withBean: false, photoPicker: picker);
    await openBeans(tester);
    await addBean(tester);
    await openCamera(tester);
    await cameraTap(tester, 'Photos');
    expect(picker.picks, 1);
    expect(find.text('Use photo'), findsNothing);
    expect(find.byType(BeanCameraScreen), findsOneWidget);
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

    await addBean(tester);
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

  testWidgets('Beans is only beans: no "Without beans", no Next', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await openBeans(tester);
    expect(find.text('Without beans'), findsNothing);
    expect(find.textContaining('Next'), findsNothing);
    expect(find.byTooltip('New bean'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(testBean));
    await tester.pumpAndSettle();
    expect(find.text('Finish'), findsOneWidget); // on Brew
    await tester.disposeDialIn(db);
  });
}
