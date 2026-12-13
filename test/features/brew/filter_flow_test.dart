import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/filter_guide_screen.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_import.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_dial_in.dart';
import 'brew_flow_test.dart' show openBrew;

Future<void> openFilter(WidgetTester tester) async {
  await openBrew(tester);
  await tester.tap(find.text('Filter'));
  await tester.pumpAndSettle();
}

const hoffmann = 'James Hoffmann V60 - One cup recipe';

/// Opens the V60 group of the list and picks Hoffmann's one cup.
Future<void> pickHoffmann(WidgetTester tester) async {
  final group = find.text('V60');
  await tester.ensureVisible(group);
  await tester.pumpAndSettle();
  await tester.tap(group);
  await tester.pumpAndSettle();
  final row = find.text(hoffmann);
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

/// Brew → the full-screen guide, already running.
Future<void> openGuide(WidgetTester tester) async {
  await openFilter(tester);
  await pickHoffmann(tester);
  await tester.tap(find.widgetWithText(ChunkyButton, 'Brew'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  expect(find.byType(FilterGuideScreen), findsOneWidget);
  expect(find.text('Get ready'), findsOneWidget);
  await tester.pump(FilterGuideScreen.leadIn);
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('filter lists the recipes; a pick shows coffee and water', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    expect(find.widgetWithText(ChunkyButton, 'Add recipe'), findsOneWidget);
    expect(find.widgetWithText(ChunkyButton, 'Brew'), findsNothing);
    await pickHoffmann(tester);
    expect(find.text(hoffmann), findsOneWidget);
    expect(find.byKey(const ValueKey('filter-coffee')), findsOneWidget);
    expect(find.byKey(const ValueKey('filter-water')), findsOneWidget);
    expect(find.byType(PourStaircase), findsOneWidget);

    // The selector goes back to the list.
    await tester.tap(find.text(hoffmann));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChunkyButton, 'Add recipe'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('changed amounts show an undo under the link; it resets them', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    await pickHoffmann(tester);
    final chip = find.byKey(const ValueKey('filter-reset-amounts'));
    expect(chip, findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(BrewScreen)),
    );
    final provider = filterControllerProvider(
      container.read(workContextControllerProvider).beanId,
    );
    final water = container.read(provider).recipe!.waterG;
    container.read(provider.notifier).setWater(water + 50);
    await tester.pumpAndSettle();
    expect(chip, findsOneWidget);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(chip, findsNothing);
    expect(container.read(provider).recipe!.waterG, water);
    await tester.disposeDialIn(db);
  });

  testWidgets('Brew starts the guide; closing keeps the brew', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openGuide(tester);
    expect(find.text('Ready when you are'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(FilterGuideScreen), findsNothing);
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(
      find.widgetWithText(ChunkyButton, 'Back to the brew'),
      findsOneWidget,
    );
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
    final recipe = seedRecipes().first;
    expect(cues.awake, isTrue);
    final before = cues.steps;

    now = now.add(Duration(seconds: recipe.startOf(1)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(cues.steps, before + 1);

    // A tick that comes late still lands on the right step: the time comes
    // from the start, not from counting ticks.
    now = now.add(Duration(seconds: recipe.totalSeconds));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    // The pours are over: the done cue, and the clock runs on until the
    // water is through.
    expect(cues.dones, 1);
    expect(cues.awake, isTrue);
    final drained = find.widgetWithText(ChunkyButton, 'Drained');
    await tester.ensureVisible(drained);
    await tester.tap(drained);
    await tester.pumpAndSettle();
    expect(cues.awake, isFalse);
    expect(find.text('Done. Enjoy!'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('leaving once the pours are over finishes the brew', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 3, 8);
    final db = await tester.pumpDialIn(
      withGrinder: true,
      brewCues: FakeBrewCues(),
      clock: () => now,
    );
    await openGuide(tester);
    now = now.add(Duration(seconds: seedRecipes().first.totalSeconds + 5));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.widgetWithText(ChunkyButton, 'Drained'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await settleDrift(tester);

    expect(find.byType(FilterGuideScreen), findsNothing);
    final brews = await tester.runAsync(() => db.select(db.brews).get());
    expect(brews!.single.method, BrewMethod.filter.name);
    expect(brews.single.outcome, BrewOutcome.finished);
    await tester.disposeDialIn(db);
  });

  testWidgets('a new recipe is saved and picked', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openFilter(tester);
    final add = find.widgetWithText(ChunkyButton, 'Add recipe');
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Morning V60');
    final save = find.widgetWithText(ChunkyButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await settleDrift(tester);

    expect(find.text('Morning V60'), findsOneWidget);
    expect(find.byKey(const ValueKey('filter-coffee')), findsOneWidget);
    final rows = await tester.runAsync(
      () => db.select(db.filterRecipes).get(),
    );
    expect(
      rows!.map((r) => RecipeCodec.decode(r.code)?.name),
      contains('Morning V60'),
    );
    await tester.disposeDialIn(db);
  });

  testWidgets('Finish / abort asks first, then Finish saves and goes home', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openGuide(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.widgetWithText(ChunkyButton, 'Fix taste'), findsNothing);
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
    final shared = seedRecipes().first.copyWith(
      name: 'Sunday Chemex',
    );
    final payload = RecipeCodec.encode(shared);
    // dialin://r/<payload> reaches the router without its host.
    GoRouter.of(tester.element(find.byType(HomeScreen))).go('/$payload');
    await tester.pumpAndSettle();
    expect(find.byType(SharedRecipeScreen), findsOneWidget);
    expect(find.text('Sunday Chemex'), findsOneWidget);

    final brewThis = find.widgetWithText(ChunkyButton, 'Brew this');
    await tester.scrollUntilVisible(
      brewThis,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(brewThis);
    await tester.pumpAndSettle();
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.text('Sunday Chemex'), findsOneWidget);
    await tester.disposeDialIn(db);
  });
}
