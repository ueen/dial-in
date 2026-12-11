// goldenTest registers its test synchronously; the returned future is only
// the test body, which the test runner awaits.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:flutter/material.dart';

Widget _dial(double press, TurnDirection finer) => SizedBox.square(
  dimension: 320,
  child: CustomPaint(
    painter: DialPainter(
      position: 9,
      clicksPerTurn: 40,
      clicksPerLabel: 4,
      labelFor: (i) => '$i',
      ghost: null,
      capColor: DialInColors.yellow,
      ink: DialInColors.ink,
      depth: SurfaceDepth.inked,
      radius: 160,
      finerTurn: finer,
      finerLabel: 'Finer',
      capPress: press,
    ),
  ),
);

void main() {
  goldenTest(
    'dial cap: up and pushed in, finer either way',
    fileName: 'dial_cap',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'up, finer counterclockwise',
          child: _dial(0, TurnDirection.counterclockwise),
        ),
        GoldenTestScenario(
          name: 'pushed in, finer clockwise',
          child: _dial(1, TurnDirection.clockwise),
        ),
      ],
    ),
  );
}
