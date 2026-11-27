import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_dial_in.dart';

void main() {
  testWidgets('home shows the four workflows in German by default', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(locale: const Locale('fr'));
    expect(find.byType(WorkflowTile), findsNWidgets(4));
    for (final t in ['Bohnen', 'Mahlen', 'Brühen', 'Schmecken & Fixen']) {
      expect(find.widgetWithText(WorkflowTile, t), findsOneWidget);
    }
    await tester.disposeDialIn(db);
  });

  testWidgets('home has the bean selector on top', (tester) async {
    final db = await tester.pumpDialIn();
    expect(find.byType(BeanBar), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Beans is the selector: tapping a bean opens Brew', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
    await tester.pumpAndSettle();
    expect(find.byType(BeanBar), findsNothing);
    await tester.tap(find.text('Demo · Ethiopia Guji'));
    await tester.pumpAndSettle();
    expect(find.text('Next: Taste & Fix'), findsOneWidget);
    expect(find.byType(BeanBar), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('walks the loop Beans → Grind → Brew → Taste → Grind', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
    await tester.pumpAndSettle();
    expect(find.text('Next: Grind'), findsOneWidget);

    for (final next in ['Brew', 'Taste & Fix', 'Grind']) {
      await tester.tap(find.textContaining('Next:'));
      await tester.pumpAndSettle();
      expect(find.text('Next: $next'), findsOneWidget);
    }
    await tester.disposeDialIn(db);
  });

  testWidgets('Grind picks the demo bean and asks for a grinder', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsOneWidget);
    expect(find.text('Demo · Ethiopia Guji'), findsOneWidget);
    expect(find.text('No grinder yet'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Grind without any bean sends you to Beans', (tester) async {
    final db = await tester.pumpDialIn(seedDemoBean: false);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsNothing);
    expect(find.textContaining('Grinding needs beans'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('set up a grinder, then save a setting for the bean', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a grinder'));
    await tester.pumpAndSettle();
    expect(find.text('New grinder'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.byType(GrinderDial), findsOneWidget);
    await tester.tap(find.text('Save for these beans'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('leaving Grind right after turning keeps the position', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a grinder'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    // Turn, then leave before the debounced write fires.
    final rect = tester.getRect(find.byType(GrinderDial));
    final gesture = await tester.startGesture(
      rect.topCenter + Offset(60, rect.height * 0.15),
    );
    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump();
    final turned = tester.widget<GrinderDial>(find.byType(GrinderDial)).clicks;
    expect(turned, isNot(0));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsNothing);
    expect(tester.takeException(), isNull);

    // The dial is where it was left.
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<GrinderDial>(find.byType(GrinderDial)).clicks,
      turned,
    );
    await tester.disposeDialIn(db);
  });

  testWidgets('finer direction, saved dots and editing the setup', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a grinder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('higher numbers'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    // − is one click down, which grinds coarser on this dial.
    final minus = tester.getCenter(find.byIcon(Icons.remove_rounded));
    final coarser = tester.getCenter(find.text('Coarser'));
    expect((minus.dx - coarser.dx).abs(), lessThan(40));

    GrinderDial dial() => tester.widget<GrinderDial>(find.byType(GrinderDial));
    expect(dial().marks, isEmpty);
    await tester.tap(find.text('Save for these beans'));
    await tester.pumpAndSettle();
    expect(dial().marks, hasLength(1));
    expect(find.text('Espresso 0.0'), findsOneWidget);

    // The setup stays editable from the screen, direction included.
    await tester.tap(find.byTooltip('Edit grinder'));
    await tester.pumpAndSettle();
    expect(find.text('Edit grinder'), findsWidgets);
    await tester.tap(find.text('lower numbers'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();
    expect(dial().grinder.scale.higherIsFiner, isFalse);
    expect(
      (tester.getCenter(find.text('Finer')).dx - minus.dx).abs(),
      lessThan(40),
    );
    await tester.disposeDialIn(db);
  });
}
