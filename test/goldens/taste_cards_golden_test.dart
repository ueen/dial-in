// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/fix_card.dart';
import 'package:dial_in/features/taste/widgets/taste_cards.dart';
import 'package:dial_in/features/taste/widgets/taste_grid.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _grinder = Grinder(
  id: 1,
  name: 'Hand grinder',
  scale: GrinderScale(),
  position: 28, // 2.1
);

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

Widget _grid(BrewMethod method, Taste? selected) => _frame(
  TasteGrid(method: method, selected: selected, onPick: (_) {}),
);

// Without beans the bubble asks for them, and no guess is shown.
Widget _fix(BrewMethod method, Taste taste) => ProviderScope(
  overrides: [selectedGrinderProvider.overrideWithValue(_grinder)],
  child: _frame(
    FixCard(
      work: TasteContext(method: method, grinder: _grinder, ticks: 28),
      fix: TasteFix.of(method, taste),
      bean: null,
    ),
  ),
);

void main() {
  goldenTest(
    'taste grid',
    fileName: 'taste_grid',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'espresso, sour + silky',
          child: _grid(
            BrewMethod.espresso,
            const CupTaste(Extraction.sour, Strength.medium),
          ),
        ),
        GoldenTestScenario(
          name: 'filter, nothing picked',
          child: _grid(BrewMethod.filter, null),
        ),
      ],
    ),
  );

  goldenTest(
    'taste fix cards',
    fileName: 'taste_fix_cards',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'grind finer',
          child: _fix(
            BrewMethod.espresso,
            const CupTaste(Extraction.sour, Strength.medium),
          ),
        ),
        GoldenTestScenario(
          name: 'sweet spot',
          child: _fix(
            BrewMethod.espresso,
            const CupTaste(Extraction.balanced, Strength.medium),
          ),
        ),
        GoldenTestScenario(
          name: 'filter: coarser, cooler',
          child: _fix(
            BrewMethod.filter,
            const CupTaste(Extraction.bitter, Strength.medium),
          ),
        ),
        GoldenTestScenario(
          name: 'help',
          child: _frame(const TasteHelpCard()),
        ),
      ],
    ),
  );
}
