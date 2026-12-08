// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:dial_in/core/widgets/title_tabs.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/grind/widgets/mini_wheel.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _grinder = Grinder(
  id: 1,
  name: 'Comandante',
  scale: GrinderScale(),
  position: 28, // 2.1
);

final _bean = Bean(
  id: 1,
  roastLevel: RoastLevel.mediumLight,
  createdAt: DateTime(2026, 12),
);

Widget _frame(Widget child) => ProviderScope(
  overrides: [selectedGrinderProvider.overrideWithValue(_grinder)],
  child: Localizations(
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
  ),
);

Widget _header(int method) => _frame(
  Row(
    children: [
      Expanded(
        child: TitleTabs<int>(
          options: const [PillOption(0, 'Espresso'), PillOption(1, 'Filter')],
          selected: method,
          onChanged: (_) {},
        ),
      ),
      const SizedBox(width: 8),
      GrindBubble(bean: _bean),
    ],
  ),
);

void main() {
  goldenTest(
    'brew header',
    fileName: 'brew_header',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(name: 'espresso', child: _header(0)),
        GoldenTestScenario(name: 'filter', child: _header(1)),
        GoldenTestScenario(
          name: 'mini wheels',
          child: _frame(
            Row(
              children: [
                for (final p in [0, 28, 60, 100])
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: MiniWheel(
                      grinder: _grinder.copyWith(position: p),
                      size: 72,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
