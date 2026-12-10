import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/marked_text.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/fix_badge.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The one thing to do (CLAUDE.md §7, §16.7). A grind fix shows the new
/// setting in the grinder's notation; yield and ratio fixes are advice.
/// Below, the grind bubble and, like on Brew, the setting to try with a
/// Set button: the fixed grind, or the espresso guess for the new ratio.
class FixCard extends StatelessWidget {
  const FixCard({
    required this.work,
    required this.fix,
    required this.bean,
    this.guessRecipe,
    super.key,
  });

  final TasteContext work;
  final TasteFix fix;
  final Bean? bean;

  /// The shot the espresso grind guess is for (with the fixed ratio).
  final EspressoRecipe? guessRecipe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final tip = fix.tip;
    final sweet = fix.action == FixAction.sweetSpot;
    final grinder = work.grinder;
    final target = work.grindAfter(fix);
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
                  child: FixBadge(fix: fix, size: 34),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (fix.action.changesGrind)
            _GrindChange(work: work, fix: fix)
          else
            Text(l10n.fixAdvice(fix.action), style: text.bodyLarge),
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
          if (!sweet) ...[
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GrindBubble(bean: bean),
            ),
            if (grinder != null && target != null && fix.action.changesGrind)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: GrindSetLine(
                  grinder: grinder,
                  ticks: target,
                  title: l10n.grindSuggestion(
                    l10n.grind(grinder.scale, target),
                  ),
                ),
              )
            else if (guessRecipe != null)
              GrindGuess(bean: bean, recipe: guessRecipe!),
          ],
        ],
      ),
    );
  }
}

class _GrindChange extends StatelessWidget {
  const _GrindChange({required this.work, required this.fix});

  final TasteContext work;
  final TasteFix fix;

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
        MarkedText(
          l10n.tasteGrindBody(grinder.name),
          style: text.bodyMedium,
        ),
      ],
    );
  }
}
