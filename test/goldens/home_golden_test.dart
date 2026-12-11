// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _bean = Bean(
  id: 1,
  title: 'Ethiopia Guji',
  roastLevel: RoastLevel.light,
  createdAt: DateTime(2026, 12),
);

const _grinder = Grinder(id: 1, name: 'Comandante', scale: GrinderScale());
final _at = DateTime(2026, 12, 10, 8);

Widget _home(Bean? bean) => ProviderScope(
  overrides: [
    selectedBeanProvider.overrideWithValue(bean),
    selectedGrinderProvider.overrideWithValue(_grinder),
    // Without a bean there is nothing to show: every tile keeps its hint.
    beansProvider.overrideWith(
      (ref) => Stream.value(bean == null ? const [] : [bean, bean]),
    ),
    grinderHistoryProvider(grinderId: 1).overrideWith(
      (ref) => Stream.value([
        GrindSetting(
          id: 1,
          beanId: bean?.id,
          grinderId: 1,
          method: BrewMethod.espresso,
          ticks: 9 * 4 + 1,
          savedAt: _at,
        ),
      ]),
    ),
    brewHistoryProvider(
      beanId: bean?.id,
      method: null,
      allBeans: bean == null,
    ).overrideWith(
      (ref) => Stream.value([
        if (bean != null)
          Brew(
            id: 1,
            beanId: bean.id,
            method: BrewMethod.espresso,
            recipe: EspressoRecipe(doseDg: 180, ratioX10: 20),
            brewedAt: _at,
          ),
      ]),
    ),
    tasteHistoryProvider(
      beanId: bean?.id,
      method: null,
      allBeans: bean == null,
    ).overrideWith(
      (ref) => Stream.value([
        if (bean != null)
          TasteRound(
            id: 1,
            beanId: bean.id,
            method: BrewMethod.espresso,
            taste: const CupTaste(Extraction.sour, Strength.medium),
            action: FixAction.grindFiner,
            tastedAt: _at,
          ),
      ]),
    ),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: DialInTheme.light(),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const SizedBox(width: 390, height: 760, child: HomeScreen()),
  ),
);

void main() {
  goldenTest(
    'home',
    fileName: 'home',
    pumpBeforeTest: pumpNTimes(2),
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'with bean',
          child: SizedBox(width: 390, height: 760, child: _home(_bean)),
        ),
        GoldenTestScenario(
          name: 'no bean',
          child: SizedBox(width: 390, height: 760, child: _home(null)),
        ),
      ],
    ),
  );
}
