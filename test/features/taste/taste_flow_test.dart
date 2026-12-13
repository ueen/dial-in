import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/brew/brew_screen.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/taste/taste_screen.dart';
import 'package:dial_in/features/taste/widgets/taste_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_dial_in.dart';
import '../brew/brew_flow_test.dart' show openBrew;

/// Brew → Fix taste, so Taste & Fix has a brew process.
Future<void> openTaste(WidgetTester tester) async {
  await openBrew(tester);
  await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
  await settleDrift(tester);
  expect(find.byType(TasteScreen), findsOneWidget);
}

/// Taps the note's save button.
Future<void> saveNote(WidgetTester tester) async {
  final save = find.byTooltip('Save note');
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await settleDrift(tester);
  expect(find.byTooltip('Note saved'), findsOneWidget);
}

void main() {
  testWidgets('the fix is only a draft note: nothing saved by default', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openTaste(tester);
    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Set & brew'));
    await settleDrift(tester);
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.text('Note for next time'), findsNothing);
    expect(await tester.runAsync(() => db.select(db.brewNotes).get()), isEmpty);
    await tester.disposeDialIn(db);
  });

  testWidgets('sour + silky → grind finer: 2.1 → 2, set & brew with a note', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openTaste(tester);
    expect(find.text('One change per shot, small steps.'), findsNothing);

    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    expect(find.text('Grind finer'), findsWidgets);
    expect(find.text('2.1'), findsWidgets);
    expect(find.text('Suggestion 2'), findsOneWidget);

    // The note for next time starts as the fix and can be edited.
    expect(find.text('Grind finer: 2.1 → 2'), findsOneWidget);
    await tester.enterText(
      find.text('Grind finer: 2.1 → 2'),
      'Grind finer: 2.1 → 2, tamp level',
    );
    await tester.tap(find.widgetWithText(ChunkyButton, 'Set & brew'));
    await settleDrift(tester);

    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.text('Note for next time'), findsOneWidget);
    expect(find.text('Grind finer: 2.1 → 2, tamp level'), findsOneWidget);
    final grinder = await tester.runAsync(
      () => db.select(db.grinders).getSingle(),
    );
    expect(grinder!.position, 24, reason: 'one click finer');
    final rounds = await tester.runAsync(() => db.select(db.tasteNotes).get());
    expect(
      rounds!.single.taste,
      const CupTaste(
        Extraction.sour,
        Strength.medium,
      ).code,
    );
    expect(rounds.single.action, FixAction.grindFiner.name);

    // Filter has no note for these beans; the × clears the espresso one.
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Note for next time'), findsNothing);
    await tester.tap(find.text('Espresso'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear note'));
    await settleDrift(tester);
    expect(find.text('Note for next time'), findsNothing);
    expect(await tester.runAsync(() => db.select(db.brewNotes).get()), isEmpty);
    await tester.disposeDialIn(db);
  });

  testWidgets('Save keeps the grinder, plans the grind, leaves a note', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openTaste(tester);

    await tester.tap(find.text('Sharp, tangy'));
    await tester.pumpAndSettle();
    expect(find.text('Set & grind'), findsNothing);
    // The note is a draft until it is saved.
    await saveNote(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save'));
    await settleDrift(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    final grinder = await tester.runAsync(
      () => db.select(db.grinders).getSingle(),
    );
    expect(grinder!.position, 28, reason: 'the grinder stays');
    final settings = await tester.runAsync(
      () => db.select(db.grindSettings).get(),
    );
    final plan = settings!.singleWhere((s) => s.planned);
    expect(plan.ticks, 24, reason: 'the suggestion ring goes to 2');
    final notes = await tester.runAsync(() => db.select(db.brewNotes).get());
    expect(notes!.single.note, 'Grind finer: 2.1 → 2');
    expect(notes.single.method, 'espresso');
    await tester.disposeDialIn(db);
  });

  testWidgets('sweet spot confirms the grind and goes home', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openTaste(tester);

    await tester.tap(find.text('Sweet, round, long finish'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Save sweet spot'));
    await settleDrift(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    final brews = await tester.runAsync(() => db.select(db.brews).get());
    expect(brews!.single.outcome, BrewOutcome.finished);
    final settings = await tester.runAsync(
      () => db.select(db.grindSettings).get(),
    );
    expect(settings!.single.good, isTrue);
    expect(settings.single.confirmed, isTrue, reason: 'tasted, not just done');
    expect(settings.single.ticks, 28);
    await tester.disposeDialIn(db);
  });

  testWidgets('yield advice leaves the grind alone; history shows it', (
    tester,
  ) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    await openTaste(tester);

    await tester.tap(find.text('Sour but syrupy'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Longer yield', findRichText: true),
      findsWidgets,
    );
    expect(find.text('Set & brew'), findsNothing);
    await saveNote(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Brew again'));
    await settleDrift(tester);
    expect(find.byType(BrewScreen), findsOneWidget);
    final grinder = await tester.runAsync(
      () => db.select(db.grinders).getSingle(),
    );
    expect(grinder!.position, 28);
    // The note carries the new yield and ratio; the recipe stays as it was.
    expect(find.text('Note for next time'), findsOneWidget);
    expect(
      find.text('Longer yield: 1:2.5 → 1:2.8'),
      findsOneWidget,
    );

    // The round shows under its brew in the brew history.
    await tester.tap(find.byTooltip('Last brews'));
    await tester.pumpAndSettle();
    expect(find.text('Sour, Thick'), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('without beans the note still reaches Brew', (tester) async {
    final db = await tester.pumpDialIn(withBean: false, withGrinder: true);
    await tester.tap(find.widgetWithText(WorkflowTile, 'Brew'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChunkyButton, 'Fix taste'));
    await settleDrift(tester);
    await tester.tap(find.text('Sour but syrupy'));
    await tester.pumpAndSettle();
    await saveNote(tester);
    await tester.tap(find.widgetWithText(ChunkyButton, 'Brew again'));
    await settleDrift(tester);
    expect(find.byType(BrewScreen), findsOneWidget);
    expect(find.text('Note for next time'), findsOneWidget);
    expect(find.textContaining('Longer yield: '), findsOneWidget);
    await tester.disposeDialIn(db);
  });

  testWidgets('the ? opens the sour-or-bitter tip on its own', (tester) async {
    final db = await tester.pumpDialIn(withGrinder: true);
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await openTaste(tester);
    expect(find.byType(TasteHelpCard), findsNothing);
    final help = find.byTooltip('Sour or bitter?');
    await tester.ensureVisible(help);
    await tester.pumpAndSettle();
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.byType(TasteHelpCard), findsOneWidget);
    // Not opened below the fold: the whole card is in the scroll view,
    // which ends above the bottom bar.
    final card = tester.getRect(find.byType(TasteHelpCard));
    expect(
      card.bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(Scrollable).first).bottom),
    );
    expect(card.top, greaterThanOrEqualTo(0));
    await tester.disposeDialIn(db);
  });
}
