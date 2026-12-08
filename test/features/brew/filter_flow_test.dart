import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/brew/filter_guide_screen.dart';
import 'package:dial_in/features/brew/widgets/recipe_import.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_dial_in.dart';
import 'brew_flow_test.dart' show openBrew;

Future<void> openFilter(WidgetTester tester) async {
  await openBrew(tester);
  await tester.tap(find.text('Filter'));
  await tester.pumpAndSettle();
}

/// Brew → the full-screen guide.
Future<void> openGuide(WidgetTester tester) async {
  await openFilter(tester);
  await tester.tap(find.widgetWithText(ChunkyButton, 'Brew'));
  await tester.pumpAndSettle();
  expect(find.byType(FilterGuideScreen), findsOneWidget);
}

void main() {
  testWidgets('filter starts from the one-cup V60 template', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    expect(find.text('Hoffmann V60 · 1 cup'), findsOneWidget);
    expect(find.text(testGrinder), findsOneWidget);
    expect(find.text('Ready when you are'), findsNothing);

    await tester.tap(find.widgetWithText(ChunkyButton, 'Brew'));
    await tester.pumpAndSettle();
    expect(find.text('Ready when you are'), findsOneWidget);

    // Closing keeps the brew; Brew is the same screen as before.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(FilterGuideScreen), findsNothing);
    expect(find.byType(BrewScreen), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the guide chimes each step, keeps awake and stops at the end', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 3, 8);
    final cues = FakeBrewCues();
    final db = await tester.pumpDialIn(
      withGrinder: true,
      brewCues: cues,
      clock: () => now,
    );
    await openGuide(tester);
    final recipe = FilterTemplate.v60OneCup.recipe();
    final start = find.widgetWithText(ChunkyButton, 'Start');
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pump(const Duration(milliseconds: 100));
    expect(cues.awake, isTrue);
    expect(cues.steps, 1, reason: 'the bloom starts at 0:00');

    now = now.add(Duration(seconds: recipe.pours[1].atSeconds));
    await tester.pump(const Duration(milliseconds: 100));
    expect(cues.steps, 2);

    // A tick that comes late still lands on the right step: the time comes
    // from the start, not from counting ticks.
    now = now.add(Duration(seconds: recipe.finishSeconds));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(cues.dones, 1);
    expect(cues.awake, isFalse);
    expect(find.text('Done. Enjoy!'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('a template from the library becomes the recipe', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    await tester.tap(find.text('Hoffmann V60 · 1 cup'));
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsOneWidget);
    await tester.tap(find.text('Hoffmann AeroPress'));
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsNothing);
    expect(find.text('Hoffmann AeroPress'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the editor saves the recipe to the library', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    await tester.tap(find.byTooltip('Edit recipe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Morning V60');
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await settleDrift(tester);

    expect(find.text('Saved to your recipes'), findsOneWidget);
    expect(find.text('Morning V60'), findsOneWidget);
    final rows = await tester.runAsync(
      () => db.select(db.filterRecipes).get(),
    );
    expect(rows, hasLength(1));
    expect(RecipeCodec.decode(rows!.single.code)?.name, 'Morning V60');

    await tester.tap(find.text('Morning V60'));
    await tester.pumpAndSettle();
    expect(find.text('My recipes'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('Finish / abort asks first, then Finish saves and goes home', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openGuide(tester);
    expect(find.widgetWithText(ChunkyButton, 'Finish'), findsNothing);
    expect(find.widgetWithText(ChunkyButton, 'Fix taste'), findsNothing);

    final start = find.widgetWithText(ChunkyButton, 'Start');
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.widgetWithText(ChunkyButton, 'Finish'), findsNothing);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Finish / abort'));
    await tester.pump();
    expect(find.widgetWithText(ChunkyButton, 'Sure?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Sure?'));
    await tester.pump();

    expect(find.widgetWithText(ChunkyButton, 'Fix taste'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Finish'));
    await settleDrift(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    final brews = await tester.runAsync(() => db.select(db.brews).get());
    expect(brews!.single.method, BrewMethod.filter.name);
    expect(brews.single.outcome, BrewOutcome.finished);
    await tester.disposeDialIn(db);
  });

  testWidgets('a shared link opens the recipe, ready to brew', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    final shared = FilterTemplate.v60.recipe().copyWith(
      name: 'Sunday Chemex',
    );
    final payload = RecipeCodec.encode(shared);
    // dialin://r/<payload> reaches the router without its host.
    GoRouter.of(tester.element(find.byType(HomeScreen))).go('/$payload');
    await tester.pumpAndSettle();
    expect(find.byType(SharedRecipeScreen), findsOneWidget);
    expect(find.text('Sunday Chemex'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChunkyButton, 'Brew this'));
    await tester.pumpAndSettle();
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.text('Sunday Chemex'), findsOneWidget);
    await tester.disposeDialIn(db);
  });
}
