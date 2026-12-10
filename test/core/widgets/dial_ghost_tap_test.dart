import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required VoidCallback onGhostTap}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: DialInTheme.light(),
          home: Center(
            child: SizedBox.square(
              dimension: 300,
              child: Dial(
                value: 0,
                clicksPerTurn: 40,
                clicksPerLabel: 4,
                labelFor: (v) => '$v',
                onChanged: (_) {},
                ghostValue: 10,
                onGhostTap: onGhostTap,
              ),
            ),
          ),
        ),
      );

  testWidgets('a tap on the ghost ring calls onGhostTap', (tester) async {
    var taps = 0;
    await pump(tester, onGhostTap: () => taps++);
    final origin = tester.getTopLeft(find.byType(Dial));
    final (:center, ring: _) = DialPainter.ghostAt(
      size: const Size.square(300),
      radius: 150,
      position: 0,
      ghost: 10,
      clicksPerTurn: 40,
    );
    await tester.tapAt(origin + center);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('a tap elsewhere on the face does not', (tester) async {
    var taps = 0;
    await pump(tester, onGhostTap: () => taps++);
    // Value 0 sits at the bottom; the ghost (a quarter turn on) does not.
    final origin = tester.getTopLeft(find.byType(Dial));
    await tester.tapAt(origin + const Offset(148, 230));
    await tester.pumpAndSettle();
    expect(taps, 0);
  });
}
