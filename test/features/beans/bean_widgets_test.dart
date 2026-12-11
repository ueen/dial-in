import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/beans/widgets/bag_toggle.dart';
import 'package:dial_in/features/beans/widgets/freshness.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: DialInTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  );

  group('bag toggle', () {
    testWidgets('names the flip and taps through', (tester) async {
      var taps = 0;
      await pump(tester, BagToggle(empty: false, onPressed: () => taps++));
      expect(find.bySemanticsLabel('Empty'), findsOneWidget);
      await tester.tap(find.byType(BagToggle));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('an empty bag offers to fill it again', (tester) async {
      await pump(tester, BagToggle(empty: true, onPressed: () {}));
      expect(find.byType(BagIcon), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Empty')), findsNothing);
    });
  });

  group('freshness range', () {
    testWidgets('ticks at the roast window, the age above it', (
      tester,
    ) async {
      await pump(
        tester,
        const FreshnessRange(
          roast: RoastLevel.medium,
          age: BeanAge(days: 12, freshness: Freshness.ideal),
        ),
      );
      expect(find.text('0'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('days'), findsOneWidget);
      expect(find.textContaining('12'), findsOneWidget);
    });

    testWidgets('without an age, just the range', (tester) async {
      await pump(tester, const FreshnessRange(roast: RoastLevel.dark));
      expect(find.text('4'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
    });

    testWidgets('the sheet lists all three bands', (tester) async {
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showFreshnessSheet(
              context,
              roast: RoastLevel.light,
              age: const BeanAge(days: 3, freshness: Freshness.resting),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Freshness'), findsOneWidget);
      expect(find.textContaining('0–10 days'), findsOneWidget);
      expect(find.textContaining('10–42 days'), findsOneWidget);
      expect(find.textContaining('42+ days'), findsOneWidget);
    });
  });
}
