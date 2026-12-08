// goldenTest registers its test synchronously; the returned future is only
// the test body, which the test runner awaits.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_tabs.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/core/widgets/dial.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:flutter/material.dart';

Widget _themed(SurfaceDepth depth, Widget child) => Theme(
  data: DialInTheme.light(depth: depth),
  child: ColoredBox(
    color: DialInColors.cream,
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  ),
);

void main() {
  for (final depth in SurfaceDepth.values) {
    goldenTest(
      'widget kit (${depth.name})',
      fileName: 'widget_kit_${depth.name}',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          GoldenTestScenario(
            name: 'buttons',
            child: _themed(
              depth,
              SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChunkyButton.next(label: 'Next: Grind', onPressed: () {}),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ChunkyButton(label: 'Save', onPressed: () {}),
                        const SizedBox(width: 10),
                        const ChunkyButton(label: 'Off', onPressed: null),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'card + pills',
            child: _themed(
              depth,
              SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ChunkyCard(
                      color: DialInColors.lime,
                      child: Text('Sweet spot'),
                    ),
                    const SizedBox(height: 12),
                    ChunkyTabs<int>(
                      options: const [
                        PillOption(0, 'Espresso'),
                        PillOption(1, 'Filter'),
                      ],
                      selected: 0,
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12),
                    PillToggle<int?>(
                      options: const [
                        PillOption(0, 'Ristretto'),
                        PillOption(1, 'Lungo'),
                      ],
                      selected: 1,
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 12),
                    PillToggle<int?>(
                      options: const [PillOption(0, 'Sour + bitter?')],
                      selected: null,
                      dashed: true,
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'dial',
            child: _themed(
              depth,
              SizedBox.square(
                dimension: 260,
                child: Dial(
                  value: 9,
                  clicksPerTurn: 40,
                  clicksPerLabel: 4,
                  labelFor: (i) => '$i',
                  ghostValue: 10,
                  finerTurn: TurnDirection.counterclockwise,
                  finerLabel: 'Finer',
                  marks: const [
                    DialMark(6, color: DialInColors.roast),
                    DialMark(7, color: DialInColors.roast),
                    DialMark(7, color: DialInColors.roast),
                    DialMark(9, color: DialInColors.roast),
                    DialMark(24, color: DialInColors.water, ring: 1),
                    DialMark(27, color: DialInColors.water, ring: 1),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'icons',
            child: _themed(
              depth,
              const Wrap(
                spacing: 12,
                children: [
                  ComicIcon(ComicIconKind.bean),
                  ComicIcon(ComicIconKind.dial),
                  ComicIcon(ComicIconKind.cup),
                  ComicIcon(ComicIconKind.tasteGrid),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
