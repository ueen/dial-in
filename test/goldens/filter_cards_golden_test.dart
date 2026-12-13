// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/pour_step_card.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

final _t0 = DateTime(2026, 12, 3, 8);
final FilterRecipe _recipe = seedRecipes().first;

Widget _frame(Widget child) => Localizations(
  locale: const Locale('en'),
  delegates: AppLocalizations.localizationsDelegates,
  child: Theme(
    data: DialInTheme.light(),
    child: ColoredBox(
      color: DialInColors.cream,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(width: 360, child: child),
      ),
    ),
  ),
);

/// The step card at [elapsed] into the brew (`null`: not started), with
/// the timer running.
Widget _card(
  Duration? elapsed, {
  FilterRecipe? recipe,
  bool gettingReady = false,
}) {
  final r = recipe ?? _recipe;
  final timer = elapsed == null
      ? ShotTimer.idle
      : ShotTimer.idle.start(_t0.subtract(elapsed));
  // The card fills the guide's height; give it a phone's share of one.
  return _frame(
    SizedBox(
      height: 460,
      child: PourStepCard(
        recipe: r,
        guide: GuideState.of(r, elapsed),
        timer: timer,
        gettingReady: gettingReady,
        onStart: () {},
        onPause: () {},
        onReset: () {},
      ),
    ),
  );
}

void main() {
  goldenTest(
    'filter cards',
    fileName: 'filter_cards',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'staircase idle',
          child: _frame(PourStaircase(recipe: _recipe)),
        ),
        GoldenTestScenario(
          name: 'staircase mid-brew',
          child: _frame(
            PourStaircase(
              recipe: _recipe,
              elapsed: const Duration(seconds: 62),
            ),
          ),
        ),
        GoldenTestScenario(name: 'step ready', child: _card(null)),
        GoldenTestScenario(
          name: 'step pouring',
          child: _card(const Duration(seconds: 62)),
        ),
        GoldenTestScenario(
          name: 'step done',
          child: _card(Duration(seconds: _recipe.totalSeconds + 5)),
        ),
        GoldenTestScenario(
          name: 'getting ready',
          child: _card(null, gettingReady: true),
        ),
        GoldenTestScenario(
          name: 'long step',
          child: _card(
            const Duration(seconds: 2),
            recipe: _recipe.copyWith(
              steps: [
                const RecipeStep(
                  'Pour 50 g of water in slow spirals from the centre out, '
                  'then swirl the brewer gently so every bit of the bed is '
                  'wet, and let it bloom without touching it again.',
                  45,
                  toGrams: 50,
                ),
                ..._recipe.steps.skip(1),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
