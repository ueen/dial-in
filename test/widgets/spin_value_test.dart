import 'package:dial_in/core/widgets/spin_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// Holds the value, as a screen would.
class _Host extends StatefulWidget {
  const _Host({required this.spinner, required this.onChanged});

  final bool spinner;
  final ValueChanged<int> onChanged;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int value = 163;

  @override
  Widget build(BuildContext context) => SpinValue(
    value: value,
    format: (v) => (v / 10).toStringAsFixed(1),
    parse: (t) {
      final d = double.tryParse(t.replaceAll(',', '.'));
      return d == null ? null : (d * 10).round();
    },
    onChanged: (v) {
      setState(() => value = v);
      widget.onChanged(v);
    },
    label: 'In (g)',
    step: 5,
    min: 10,
    max: 300,
    spinner: widget.spinner,
  );
}

void main() {
  testWidgets('arrows snap to the next multiple of the step', (tester) async {
    final values = <int>[];
    await tester.pumpApp(_Host(spinner: false, onChanged: values.add));
    await tester.tap(find.bySemanticsLabel('In (g) +'));
    await tester.pumpAndSettle();
    expect(values.last, 165);
    expect(find.text('16.5'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('In (g) −'));
    await tester.pumpAndSettle();
    expect(values.last, 160);
  });

  testWidgets('a swipe up rolls a step per notch', (tester) async {
    final values = <int>[];
    await tester.pumpApp(_Host(spinner: true, onChanged: values.add));
    // Past the touch slop first, then two and a half notches.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('16.3')),
    );
    await gesture.moveBy(const Offset(0, -20));
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(const Offset(0, -SpinValue.swipeStep / 2));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(values, [165, 170], reason: 'snap to 16.5, then a full step');
  });

  testWidgets('a tap edits the number inline and clamps it', (tester) async {
    final values = <int>[];
    await tester.pumpApp(_Host(spinner: true, onChanged: values.add));
    await tester.tap(find.text('16.3'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '18,2');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(values.last, 182);

    await tester.tap(find.text('18.2'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '999');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(values.last, 300);
  });
}
