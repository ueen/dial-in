import 'package:dial_in/app/app.dart';
import 'package:dial_in/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpDialIn(WidgetTester tester, Locale locale) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: DialInApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('home shows the four workflows in German by default', (
    tester,
  ) async {
    await pumpDialIn(tester, const Locale('fr'));
    expect(find.byType(WorkflowTile), findsNWidgets(4));
    for (final t in ['Bohnen', 'Mahlen', 'Brühen', 'Schmecken & Fixen']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('walks the loop Beans → Grind → Brew → Taste → Grind', (
    tester,
  ) async {
    await pumpDialIn(tester, const Locale('en'));
    await tester.tap(find.text('Beans'));
    await tester.pumpAndSettle();
    expect(find.text('Next: Grind'), findsOneWidget);

    for (final next in ['Brew', 'Taste & Fix', 'Grind']) {
      await tester.tap(find.textContaining('Next:'));
      await tester.pumpAndSettle();
      expect(find.text('Next: $next'), findsOneWidget);
    }
  });
}
