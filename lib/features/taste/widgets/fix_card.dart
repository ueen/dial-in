import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/fix_badge.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The one thing to do (CLAUDE.md §7, §16.7). A grind fix shows the new
/// setting in the grinder's notation and the step size; yield and ratio
/// fixes are advice only.
class FixCard extends StatelessWidget {
  const FixCard({
    required this.work,
    required this.fix,
    required this.onStep,
    super.key,
  });

  final TasteContext work;
  final TasteFix fix;

  /// Saves the grinder's step size.
  final void Function(Grinder grinder, int clicks) onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final tip = fix.tip;
    final sweet = fix.action == FixAction.sweetSpot;
    return ChunkyCard(
      color: sweet ? DialInColors.yellow : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tasteFix, style: text.labelMedium),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fixActionName(fix.action),
                  style: text.headlineSmall,
                ),
              ),
              if (sweet)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 32,
                  color: DialInColors.ink,
                )
              else if (FixBadge.hasBadge(fix))
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FixBadge(fix: fix, scale: 1.4),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (fix.action.changesGrind)
            _GrindChange(work: work, fix: fix, onStep: onStep)
          else
            ..._advice(context),
          if (tip != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.fixTip(tip), style: text.bodyMedium)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _advice(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final (lo, hi) = yieldStepDg(fix.size);
    final grams = '${l10n.tenths(lo)}–${l10n.tenths(hi)}';
    final ratioStep = l10n.tenths(ratioStepX10(fix.size));
    final body = switch (fix.action) {
      FixAction.longerYield => l10n.tasteLongerYieldBody(grams),
      FixAction.shorterYield => l10n.tasteShorterYieldBody(grams),
      FixAction.moreWater => l10n.tasteMoreWaterBody(ratioStep),
      FixAction.lessWater => l10n.tasteLessWaterBody(ratioStep),
      FixAction.sweetSpot => l10n.tasteSweetSpotBody,
      FixAction.puckPrep => l10n.tastePuckPrepBody,
      FixAction.evenBed => l10n.tasteEvenBedBody,
      FixAction.grindFiner || FixAction.grindCoarser => '',
    };
    final brew = work.brew;
    final sign = switch (fix.action) {
      FixAction.longerYield => 1,
      FixAction.shorterYield => -1,
      _ => 0,
    };
    return [
      Text(body, style: text.bodyLarge),
      if (brew != null && brew.method == BrewMethod.espresso && sign != 0)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.tasteYieldTarget(
              l10n.tenths(brew.recipe.yieldDg),
              [
                brew.recipe.yieldDg + sign * lo,
                brew.recipe.yieldDg + sign * hi,
              ].map(l10n.tenths).join('–'),
            ),
            style: text.titleLarge,
          ),
        ),
    ];
  }
}

class _GrindChange extends StatelessWidget {
  const _GrindChange({
    required this.work,
    required this.fix,
    required this.onStep,
  });

  final TasteContext work;
  final TasteFix fix;
  final void Function(Grinder grinder, int clicks) onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final grinder = work.grinder;
    final from = work.ticks;
    final to = work.grindAfter(fix);
    if (grinder == null || from == null || to == null) {
      return Text(l10n.tasteNoGrinder, style: text.bodyLarge);
    }
    const reading = TextStyle(
      fontFamily: DialInFonts.display,
      fontWeight: FontWeight.w800,
      fontSize: 40,
      height: 1.1,
      color: DialInColors.ink,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label:
              '${l10n.grind(grinder.scale, from)} → '
              '${l10n.grind(grinder.scale, to)}',
          excludeSemantics: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                l10n.grind(grinder.scale, from),
                style: reading.copyWith(color: DialInColors.caramel),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 32),
              Text(l10n.grind(grinder.scale, to), style: reading),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.tasteGrindBody(grinder.name), style: text.bodyMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: Text(l10n.tasteStep, style: text.titleMedium)),
            const SizedBox(width: 8),
            NumberStepper(
              value: grinder.fixStepClicks,
              min: 1,
              max: 9,
              format: l10n.tasteStepClicks,
              semanticLabel: l10n.tasteStep,
              onChanged: (clicks) => onStep(grinder, clicks),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.tasteStepHint, style: text.bodySmall),
      ],
    );
  }
}
