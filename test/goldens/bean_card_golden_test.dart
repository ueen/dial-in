// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/beans/beans_screen.dart';
import 'package:dial_in/features/beans/widgets/freshness.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _created = DateTime(2026, 11);

Widget _card(Bean bean, {bool selected = false, int? ageDays}) => ProviderScope(
  child: Localizations(
    locale: const Locale('en'),
    delegates: AppLocalizations.localizationsDelegates,
    child: Theme(
      data: DialInTheme.light(),
      child: ColoredBox(
        color: DialInColors.cream,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: 170,
            height: 220,
            child: BeanCard(
              bean: bean,
              selected: selected,
              age: ageDays == null
                  ? null
                  : BeanAge.of(
                      roastDate: DateTime(2026, 11, 28 - ageDays),
                      roast: bean.roastLevel,
                      now: DateTime(2026, 11, 28),
                    ),
              onTap: () {},
              onEdit: () {},
              onEmpty: () {},
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  goldenTest(
    'bean cards',
    fileName: 'bean_cards',
    builder: () => GoldenTestGroup(
      columns: 3,
      children: [
        GoldenTestScenario(
          name: 'selected, ideal',
          child: _card(
            Bean(
              id: 1,
              title: 'Ethiopia Guji',
              roastLevel: RoastLevel.mediumLight,
              createdAt: _created,
            ),
            selected: true,
            ageDays: 12,
          ),
        ),
        GoldenTestScenario(
          name: 'untitled, no roast date',
          child: _card(
            Bean(
              id: 2,
              roastLevel: RoastLevel.extremelyLight,
              createdAt: _created,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'long title, fading',
          child: _card(
            Bean(
              id: 3,
              title: 'Brazil Cerrado Mineiro Pulped Natural',
              roastLevel: RoastLevel.dark,
              createdAt: _created,
            ),
            ageDays: 60,
          ),
        ),
        GoldenTestScenario(
          name: 'freshness range',
          child: Localizations(
            locale: const Locale('en'),
            delegates: AppLocalizations.localizationsDelegates,
            child: Theme(
              data: DialInTheme.light(),
              child: ColoredBox(
                color: DialInColors.cream,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 300,
                    child: FreshnessRange(
                      roast: RoastLevel.mediumLight,
                      age: BeanAge.of(
                        roastDate: DateTime(2026, 11, 16),
                        roast: RoastLevel.mediumLight,
                        now: DateTime(2026, 11, 28),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
