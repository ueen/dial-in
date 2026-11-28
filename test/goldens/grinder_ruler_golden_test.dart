// goldenTest registers its test synchronously.
// ignore_for_file: discarded_futures

import 'package:alchemist/alchemist.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/features/grind/widgets/grinder_ruler.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

Widget _ruler(GrinderScale scale) => Localizations(
  locale: const Locale('en'),
  delegates: AppLocalizations.localizationsDelegates,
  child: ColoredBox(
    color: DialInColors.cream,
    child: SizedBox(
      width: 420,
      child: GrinderRuler(scale: scale),
    ),
  ),
);

void main() {
  goldenTest(
    'grinder ruler',
    fileName: 'grinder_ruler',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: '0–9, 3 clicks, finer towards lower',
          child: _ruler(const GrinderScale()),
        ),
        GoldenTestScenario(
          name: '1–6, no sub-steps, finer towards higher',
          child: _ruler(
            const GrinderScale(
              firstNumber: 1,
              lastNumber: 6,
              stepsPerNumber: 1,
              higherIsFiner: true,
            ),
          ),
        ),
        GoldenTestScenario(
          name: '0–40, 6 clicks: squeezed, every n-th number',
          child: _ruler(const GrinderScale(lastNumber: 40, stepsPerNumber: 6)),
        ),
      ],
    ),
  );
}
