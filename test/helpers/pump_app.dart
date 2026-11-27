import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wraps [child] in the app theme and localisations.
Widget wrapApp(
  Widget child, {
  Locale locale = const Locale('en'),
  SurfaceDepth depth = SurfaceDepth.glossy,
}) => MaterialApp(
  theme: DialInTheme.light(depth: depth),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget child, {Locale locale = const Locale('en')}) =>
      pumpWidget(wrapApp(child, locale: locale));
}
