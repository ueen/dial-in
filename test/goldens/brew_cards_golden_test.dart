// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/brew/widgets/shot_timer_card.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

final _t0 = DateTime(2026, 12, 3, 8);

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

Widget _editor(EspressoDraft draft) => _frame(
  RecipeEditor(
    draft: draft,
    onDose: (_) {},
    onRatio: (_) {},
    onYield: (_) {},
    onLink: (_) {},
  ),
);

Widget _timer(ShotTimer timer) => _frame(
  ShotTimerCard(
    timer: timer,
    target: RoastDefaults.seconds,
    now: () => _t0.add(const Duration(milliseconds: 28400)),
    onStart: () {},
    onStop: () {},
    onReset: () {},
    onTyped: (_) {},
  ),
);

void main() {
  goldenTest(
    'brew cards',
    fileName: 'brew_cards',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'keep dose',
          child: _editor(const EspressoDraft(recipe: EspressoRecipe.standard)),
        ),
        GoldenTestScenario(
          name: 'keep yield',
          child: _editor(
            EspressoDraft(
              recipe: EspressoRecipe(doseDg: 182, ratioX10: 25),
              link: ChainLink.ratioOut,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'timer idle',
          child: _timer(ShotTimer.idle),
        ),
        GoldenTestScenario(
          name: 'timer stopped in target',
          child: _timer(
            const ShotTimer(banked: Duration(milliseconds: 28400)),
          ),
        ),
      ],
    ),
  );
}
