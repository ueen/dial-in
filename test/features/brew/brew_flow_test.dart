import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/brew/widgets/brew_history.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/grind/widgets/grind_panel.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/taste/taste_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_dial_in.dart';

/// Beans → tap the bean → Brew, with the bean picked.
Future<void> openBrew(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(WorkflowTile, 'Beans'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(testBean));
  await tester.pumpAndSettle();
  expect(find.byType(BrewScreen), findsOneWidget);
}

void main() {
  testWidgets('Brew starts from the roast defaults with the grind on top', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    // Medium-light is in the light band: 16 g at 1:2.5.
    expect(find.text('16'), findsOneWidget);
    expect(find.text('1:2.5'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('2.1'), findsOneWidget);
    expect(find.text(testGrinder), findsOneWidget);

    // The chain: keep dose, so + on In moves Out. Grams step by 0.5.
    await tester.tap(find.bySemanticsLabel('In (g) +'));
    await tester.pump();
    expect(find.text('16.5'), findsOneWidget);
    expect(find.text('41.3'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the small wheel opens Grind as a sheet', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.text(testGrinder));
    await tester.pumpAndSettle();
    expect(find.byType(GrindPanel), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the pin makes the current setting the suggestion', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.text(testGrinder));
    await tester.pumpAndSettle();
    expect(find.textContaining('Suggestion'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Make this the suggestion'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    final saved = await tester.runAsync(
      () => db.select(db.grindSettings).get(),
    );
    expect(saved!.single.planned, isTrue);
    expect(saved.single.good, isFalse, reason: 'no dot on the wheel');
    expect(saved.single.ticks, 28);
    expect(find.textContaining('Suggestion 2.1'), findsOneWidget);
    expect(find.bySemanticsLabel('On the suggestion'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Finish saves a good brew and goes home', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Finish'));
    // markGood runs a Drift transaction, which needs the real event loop.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    final brews = await tester.runAsync(() => db.select(db.brews).get());
    expect(brews!.single.outcome, BrewOutcome.finished);
    expect(brews.single.grindTicks, 28);
    final good = await tester.runAsync(
      () => db.select(db.grindSettings).get(),
    );
    expect(good!.single.good, isTrue, reason: 'it counts on the wheel');
    await tester.disposeDialIn(db);
  });

  testWidgets('Fix taste hands the brew to Taste & Fix; ✕ clears it', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);

    expect(find.byType(TasteScreen), findsOneWidget);
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    expect(find.textContaining('2.1 · $testGrinder'), findsOneWidget);
    final settings = await tester.runAsync(
      () => db.select(db.grindSettings).get(),
    );
    // Grind no longer saves: the brew logs its grind as a try, not good.
    expect(settings, hasLength(1));
    expect(settings!.single.good, isFalse);

    await tester.tap(find.byTooltip('Clear brew'));
    await tester.pumpAndSettle();
    expect(find.text('No brew yet'), findsOneWidget);

    // The empty box opens the last brews; picking one brings it back.
    await tester.tap(find.text('No brew yet'));
    await settleDrift(tester);
    expect(find.byType(BrewHistorySheet), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(BrewHistorySheet),
            matching: find.textContaining('1:2.5'),
          )
          .first,
    );
    await settleDrift(tester);
    expect(find.text('No brew yet'), findsNothing);
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('without beans, Brew keeps only the recipe', (tester) async {
    final db = await tester.pumpDialIn(withBean: false, withGrinder: true);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Grind: Pick beans to grind'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ChunkyButton, 'Finish'));
    await tester.pumpAndSettle();
    final brews = await tester.runAsync(
      () => DriftBrewRepository(db)
          .watchGood(
            beanId: null,
            grinderId: 1,
            method: BrewMethod.espresso,
          )
          .first,
    );
    expect(brews, isEmpty, reason: 'no grinder without beans');
    await tester.disposeDialIn(db);
  });

  testWidgets('a preset tapped again goes back to the roast default', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.text('Lungo'));
    await tester.pumpAndSettle();
    expect(find.text('1:3.5'), findsOneWidget);
    expect(find.text('56'), findsOneWidget);
    await tester.tap(find.text('Lungo'));
    await tester.pumpAndSettle();
    expect(find.text('1:2.5'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the last brews open from the app bar', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.byTooltip('Last brews'));
    await tester.pumpAndSettle();
    expect(find.text('No brews yet.'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await settleDrift(tester);
    expect(find.byType(BrewScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Last brews'));
    await tester.pumpAndSettle();
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    expect(find.textContaining('2.1 · $testGrinder'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('history chips can be let go; the list changes in place', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await settleDrift(tester);
    await tester.tap(find.text('Filter'));
    await settleDrift(tester);

    // Filter brews of this bean: none yet.
    await tester.tap(find.byTooltip('Last brews'));
    await settleDrift(tester);
    expect(find.text('No brews yet.'), findsOneWidget);

    // Letting go of the method shows the espresso, named as such.
    await tester.tap(find.byKey(const ValueKey('history-method')));
    await settleDrift(tester);
    expect(find.text('No brews yet.'), findsNothing);
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    expect(find.textContaining('Espresso · 2.1'), findsOneWidget);

    // Letting go of the bean too keeps it, with the bean's name.
    await tester.tap(find.byKey(const ValueKey('history-bean')));
    await settleDrift(tester);
    expect(find.textContaining('Espresso · $testBean'), findsOneWidget);

    // Both back on: gone again.
    await tester.tap(find.byKey(const ValueKey('history-bean')));
    await tester.tap(find.byKey(const ValueKey('history-method')));
    await settleDrift(tester);
    expect(find.text('16 g → 40 g · 1:2.5'), findsNothing);
    expect(find.text('No brews yet.'), findsOneWidget);

    // Let go and closed: the next opening starts with both on again.
    await tester.tap(find.byKey(const ValueKey('history-method')));
    await settleDrift(tester);
    expect(find.text('No brews yet.'), findsNothing);
    Navigator.of(tester.element(find.byType(BrewHistorySheet))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Last brews'));
    await settleDrift(tester);
    expect(find.text('No brews yet.'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Taste & Fix picks which brew to fix from the history', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await settleDrift(tester);
    await tester.tap(find.text('Lungo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    expect(find.byType(TasteScreen), findsOneWidget);
    expect(find.text('16 g → 56 g · 1:3.5'), findsOneWidget);

    await tester.tap(find.text('16 g → 56 g · 1:3.5'));
    await settleDrift(tester);
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    await tester.tap(find.text('16 g → 40 g · 1:2.5'));
    await settleDrift(tester);
    expect(find.byType(TasteScreen), findsOneWidget);
    expect(find.text('16 g → 40 g · 1:2.5'), findsOneWidget);
    expect(find.text('16 g → 56 g · 1:3.5'), findsNothing);
    await tester.disposeDialIn(db);
  });

  testWidgets('the Fix card holds the grind bubble and the new grind', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Finish'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await settleDrift(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    expect(find.byType(TasteScreen), findsOneWidget);
    // Nothing tasted yet: no card, no bubble.
    expect(find.byType(GrindBubble), findsNothing);
    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindBubble), findsOneWidget);
    expect(find.byType(GrindSetLine), findsOneWidget);
    // A yield fix keeps the grind: no bubble, the next shot instead, and
    // the dose as the other way; no keep button, edits save themselves.
    await tester.ensureVisible(find.text('Nice, but too intense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nice, but too intense'));
    await tester.pumpAndSettle();
    expect(find.byType(GrindBubble), findsNothing);
    expect(find.byType(RecipeEditor), findsOneWidget);
    expect(find.textContaining('Or: '), findsOneWidget);
    expect(find.textContaining('Keep'), findsNothing);
    await tester.disposeDialIn(db);
  });

  testWidgets('the shot time is typed in place; buttons step aside', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openBrew(tester);
    await tester.scrollUntilVisible(
      find.text('Shot timer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('0.0 s'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.enterText(find.byType(TextField), '28,4');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChunkyButton, 'Finish'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('28.4 s'), findsOneWidget);
    expect(find.widgetWithText(ChunkyButton, 'Finish'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Taste & Fix without a brew says so', (tester) async {
    final db = await tester.pumpDialIn();
    await tester.tap(find.widgetWithText(WorkflowTile, 'Taste & Fix'));
    await tester.pumpAndSettle();
    expect(find.text('No brew yet'), findsOneWidget);
    expect(find.text('Tap to pick one of your last brews.'), findsOneWidget);
    await tester.disposeDialIn(db);
  });
}
