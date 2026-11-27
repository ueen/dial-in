import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  group('ChunkyButton', () {
    testWidgets('calls onPressed on tap', (tester) async {
      var taps = 0;
      await tester.pumpApp(ChunkyButton(label: 'Go', onPressed: () => taps++));
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('is a labelled, disabled button without onPressed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(const ChunkyButton(label: 'Go', onPressed: null));
      expect(
        tester.getSemantics(find.byType(ChunkyButton)),
        matchesSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
        ),
      );
      handle.dispose();
    });
  });

  group('PillToggle', () {
    testWidgets('reports the tapped option', (tester) async {
      String? picked;
      await tester.pumpApp(
        PillToggle<String>(
          options: const [PillOption('a', 'Alpha'), PillOption('b', 'Beta')],
          selected: 'a',
          onChanged: (v) => picked = v,
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      expect(picked, 'b');
    });
  });

  group('Dial', () {
    Widget dial({
      required int value,
      required ValueChanged<int> onChanged,
      int? max,
    }) => SizedBox(
      width: 300,
      child: Dial(
        value: value,
        clicksPerTurn: 40,
        clicksPerLabel: 4,
        labelFor: (i) => '$i',
        minValue: 0,
        maxValue: max,
        semanticLabel: 'Grinder dial',
        onChanged: onChanged,
      ),
    );

    testWidgets('steps one click per accessibility increase/decrease', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final values = <int>[];
      await tester.pumpApp(dial(value: 5, onChanged: values.add));
      tester.semantics.increase(find.semantics.byLabel('Grinder dial'));
      await tester.pump();
      tester.semantics.decrease(find.semantics.byLabel('Grinder dial'));
      await tester.pumpAndSettle();
      expect(values, [6, 5]);
      handle.dispose();
    });

    testWidgets('a drag turns the dial click by click', (tester) async {
      final values = <int>[];
      await tester.pumpApp(dial(value: 0, onChanged: values.add));
      final rect = tester.getRect(find.byType(Dial));
      // Drag across the top of the wheel from right to left: the face turns
      // counter-clockwise, so higher numbers come under the pointer.
      final gesture = await tester.startGesture(
        rect.topCenter + Offset(60, rect.height * 0.15),
      );
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(values, isNotEmpty);
      expect(values.first, 1);
      // Click by click, no jumps.
      for (var i = 1; i < values.length; i++) {
        expect((values[i] - values[i - 1]).abs(), 1);
      }
    });

    testWidgets('never goes past its limits', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <int>[];
      await tester.pumpApp(dial(value: 3, max: 3, onChanged: values.add));
      final semantics = tester.getSemantics(find.byType(Dial));
      expect(
        semantics,
        matchesSemantics(
          isSlider: true,
          label: 'Grinder dial',
          value: '3',
          decreasedValue: '2',
          hasDecreaseAction: true,
        ),
      );
      expect(values, isEmpty);
      handle.dispose();
    });
  });
}
