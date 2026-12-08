import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/grind/grind_screen.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/taste/taste_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_dial_in.dart';

void main() {
  testWidgets('home is in English, whatever the device language', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(locale: const Locale('de'));
    expect(find.byType(WorkflowTile), findsNWidgets(4));
    for (final t in ['Beans', 'Grind', 'Brew', 'Taste & Fix']) {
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
    await tester.tap(find.text(testBean));
    await tester.pumpAndSettle();
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.byType(BeanBar), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('walks the loop Beans → Grind → Brew → Taste → Grind', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
    await tester.pumpAndSettle();
    expect(find.text('Next: Grind'), findsOneWidget);

    await tester.tap(find.text('Next: Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: Brew'));
    await tester.pumpAndSettle();
    expect(find.byType(BrewScreen), findsOneWidget);

    // Brew hands the shot to Taste & Fix; a grind fix sets the grinder and
    // goes back to Brew.
    await tester.tap(find.text('Fix taste'));
    await settleDrift(tester);
    expect(find.byType(TasteScreen), findsOneWidget);
    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set & brew'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byType(BrewScreen), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Grind picks the only bean and asks for a grinder', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsOneWidget);
    expect(find.text(testBean), findsOneWidget);
    expect(find.text('No grinder yet'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Grind without any bean sends you to Beans', (tester) async {
    final db = await tester.pumpDialIn(withBean: false);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsNothing);
    expect(find.textContaining('Grinding needs beans'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('a new grinder needs a name; the cap resets the dial', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a grinder'));
    await tester.pumpAndSettle();
    expect(find.text('New grinder'), findsOneWidget);

    ChunkyButton save() =>
        tester.widget<ChunkyButton>(find.widgetWithText(ChunkyButton, 'Save'));
    expect(save().onPressed, isNull, reason: 'no default name');
    await tester.enterText(find.byType(TextField), 'Comandante');
    await tester.pump();
    expect(save().onPressed, isNotNull);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    GrinderDial dial() => tester.widget<GrinderDial>(find.byType(GrinderDial));
    expect(dial().grinder.name, 'Comandante');
    expect(find.text('Save for Espresso'), findsNothing);
    final opened = dial().ticks;
    await _turnDial(tester);
    expect(dial().ticks, isNot(opened));

    // A tap on the cap goes back to where the dial was.
    await tester.tapAt(tester.getCenter(find.byType(GrinderDial)));
    await tester.pumpAndSettle();
    expect(dial().ticks, opened);
    // Nothing saved yet: a second tap has nowhere to go.
    await tester.tapAt(tester.getCenter(find.byType(GrinderDial)));
    await tester.pumpAndSettle();
    expect(dial().ticks, opened);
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
    await tester.enterText(find.byType(TextField), 'My grinder');
    await tester.pump();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    // Turn, then leave before the debounced write fires.
    await _turnDial(tester);
    final turned = tester.widget<GrinderDial>(find.byType(GrinderDial)).ticks;
    expect(turned, isNot(0));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(GrindScreen), findsNothing);
    expect(tester.takeException(), isNull);

    // The dial is where it was left.
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<GrinderDial>(find.byType(GrinderDial)).ticks,
      turned,
    );
    await tester.disposeDialIn(db);
  });

  testWidgets('finer direction, stepped dials and editing the setup', (
    tester,
  ) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Grind'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up a grinder'));
    await tester.pumpAndSettle();
    expect(find.text('Continuous'), findsOneWidget, reason: 'the default');
    await tester.enterText(find.byType(TextField), 'My grinder');
    await tester.tap(find.widgetWithText(ChunkyButton, 'Flip'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();

    GrinderDial dial() => tester.widget<GrinderDial>(find.byType(GrinderDial));
    expect(dial().grinder.scale.higherIsFiner, isTrue);
    expect(dial().grinder.scale.continuous, isTrue);

    // The setup stays editable from the grinder picker.
    await tester.tap(find.text('My grinder').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit grinder'));
    await tester.pumpAndSettle();
    expect(find.text('Edit grinder'), findsWidgets);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Flip'));
    await tester.tap(find.text('Stepped'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await tester.pumpAndSettle();
    expect(dial().grinder.scale.higherIsFiner, isFalse);
    expect(dial().grinder.scale.continuous, isFalse);
    await tester.disposeDialIn(db);
  });
}

/// Drags the grinder dial a few clicks.
Future<void> _turnDial(WidgetTester tester) async {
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
}
