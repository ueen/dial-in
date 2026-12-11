// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _bean = Bean(
  id: 1,
  title: 'Ethiopia Guji',
  roastLevel: RoastLevel.light,
  createdAt: DateTime(2026, 12),
);

Widget _home(Bean? bean) => ProviderScope(
  overrides: [selectedBeanProvider.overrideWithValue(bean)],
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
