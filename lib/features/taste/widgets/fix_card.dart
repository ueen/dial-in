import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/marked_text.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor_sheet.dart';
import 'package:dial_in/features/taste/taste_controller.dart';
import 'package:dial_in/features/taste/widgets/fix_badge.dart';
import 'package:dial_in/features/taste/widgets/taste_grid.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The one thing to do (CLAUDE.md §7, §16.7), and where it has one, a dose
/// alternative to swap to. Advice only points the way; a grind fix shows
/// the new setting in the grinder's notation. For espresso, a yield fix or
/// the dose alternative brings the shot's In · Ratio · Out, prefilled and
/// editable (kept for the bean as it is edited), with the grind guess for
/// it. A grind fix brings the grind bubble and the new setting with a Set
/// button. The note for the next brew closes the card.
class FixCard extends ConsumerWidget {
  const FixCard({
    required this.work,
    required this.fix,
    required this.bean,
    this.taste,
    this.other,
    this.onOther,
    this.shot,
    this.onShot,
    this.cup,
    this.onCup,
    this.note,
    super.key,
  });

  final TasteContext work;
  final TasteFix fix;
  final Bean? bean;

  /// The cell picked: the card wears its colour and its words ("Bitter but
  /// hollow"); the tabs and the brew above already say which table.
  final Taste? taste;

  /// The other way to the cup (the dose alternative, or back to the fix),
  /// offered as an "Or" chip that swaps to it.
  final TasteFix? other;
  final VoidCallback? onOther;

  /// The next shot, for a yield fix or the dose alternative (espresso).
  final EspressoDraft? shot;
  final ValueChanged<EspressoDraft>? onShot;

  /// The next cup's coffee and water, for a ratio or dose fix (filter).
  final FilterDraft? cup;
  final ValueChanged<FilterDraft>? onCup;

  /// The note for the next brew, under a line at the bottom.
  final Widget? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sweet = fix.action == FixAction.sweetSpot;
    // The sweet spot wears its grid cell's roast brown with cream text.
    final base = Theme.of(context);
    final theme = !sweet
        ? base
        : base.copyWith(
            textTheme: base.textTheme.apply(
              bodyColor: DialInColors.cream,
              displayColor: DialInColors.cream,
            ),
            iconTheme: base.iconTheme.copyWith(color: DialInColors.cream),
            colorScheme: base.colorScheme.copyWith(
              onSurface: DialInColors.cream,
              onSurfaceVariant: DialInColors.cream.withValues(alpha: 0.75),
            ),
          );
    final text = theme.textTheme;
    final tip = fix.tip;
    final grinder = work.grinder;
    final target = work.grindAfter(fix);
    final shot = this.shot;
    final cup = this.cup;
    final other = this.other;
    final grindChange = fix.action.changesGrind;
    final orChip = other == null
        ? null
        : _OrChip(
            label: l10n.tasteOr(l10n.fixActionName(other.action)),
            onPressed: onOther,
          );
    final card = ChunkyCard(
      // On brown the white swash would fight the title: blurred, as on
      // the grid's cell.
      swashBlur: sweet ? 2.5 : 0,
      color: switch (taste) {
        _ when sweet => DialInColors.roast,
        final CupTaste t => tasteTint(context, t),
        _ => null,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            switch (taste) {
              final CupTaste t => l10n.tasteFeel(work.method, t),
              Channeling() => l10n.tasteChanneling,
              null => l10n.methodName(work.method),
            },
            style: text.titleSmall,
          ),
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
                  color: DialInColors.cream,
                )
              else if (FixBadge.hasBadge(fix))
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FixBadge(fix: fix, size: 34),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (grindChange)
            _GrindChange(work: work)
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
          if (shot != null) ...[
            const SizedBox(height: 14),
            _NextShot(work: work, shot: shot, onShot: onShot),
            GrindGuess(bean: bean, recipe: shot.recipe, grinder: grinder),
          ],
          if (cup != null) ...[
            const SizedBox(height: 14),
            _NextCup(work: work, cup: cup, onCup: onCup),
          ],
          // The dose alternative beside the grind bubble, or under the shot.
          if (orChip != null || grindChange) ...[
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (orChip != null) Flexible(child: orChip),
                  const Spacer(),
                  if (grindChange) GrindBubble(bean: bean),
                ],
              ),
            ),
          ],
          if (grindChange && grinder != null && target != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GrindSetLine(
                grinder: grinder,
                ticks: target,
                title: l10n.grindSuggestion(
                  l10n.grind(grinder.scale, target),
                ),
              ),
            ),
          if (note != null) ...[
            Divider(
              height: 18,
              thickness: 1.5,
              color: (sweet ? DialInColors.cream : DialInColors.ink).withValues(
                alpha: sweet ? 0.35 : 0.18,
              ),
            ),
            note!,
          ],
        ],
      ),
    );
    if (!sweet) return card;
    return Theme(
      data: theme,
      child: card,
    );
  }
}

/// The next shot's In · Ratio · Out, editable; an edit is kept for this
/// bean, so Brew starts there (and its custom chip holds it).
class _NextShot extends ConsumerWidget {
  const _NextShot({required this.work, required this.shot, this.onShot});

  final TasteContext work;
  final EspressoDraft shot;
  final ValueChanged<EspressoDraft>? onShot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Every edit is kept for the bean: Brew starts there next time.
    void edit(EspressoDraft d) {
      onShot?.call(d);
      unawaited(
        ref
            .read(espressoControllerProvider(work.beanId).notifier)
            .plan(d.recipe),
      );
    }

    return RecipeEditor(
      draft: shot,
      onDose: (v) => edit(shot.withDose(v)),
      onRatio: (v) => edit(shot.withRatio(v)),
      onYield: (v) => edit(shot.withYield(v)),
      onLink: (l) => edit(shot.withLink(l)),
    );
  }
}

/// The next cup's coffee and water as in Brew's recipe card, optionally
/// chained; an edit is kept for the bean and the recipe (Brew starts
/// there next time).
class _NextCup extends ConsumerWidget {
  const _NextCup({required this.work, required this.cup, this.onCup});

  final TasteContext work;
  final FilterDraft cup;
  final ValueChanged<FilterDraft>? onCup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final r = cup.recipe!;
    void edit(FilterDraft d) {
      onCup?.call(d);
      unawaited(
        ref
            .read(filterControllerProvider(work.beanId).notifier)
            .plan(d.recipe!, linked: d.linked),
      );
    }

    return Row(
      children: [
        Expanded(
          child: RecipeValue(
            key: const Key('fix-coffee'),
            label: l10n.filterCoffeeGrams,
            format: l10n.tenths,
            value: r.doseDg,
            step: 10,
            min: FilterRecipe.minDoseDg,
            max: FilterRecipe.maxDoseDg,
            onChanged: (v) => edit(cup.withDose(v)),
          ),
        ),
        ChainLinkButton(
          active: cup.linked,
          label: l10n.filterLink,
          onPressed: () => edit(cup.toggledLink()),
        ),
        Expanded(
          child: RecipeValue(
            key: const Key('fix-water'),
            label: l10n.filterWaterGrams,
            format: (v) => '$v',
            value: r.waterG,
            step: 10,
            min: FilterRecipe.minWaterG,
            max: FilterRecipe.maxWaterG,
            parse: wholeFrom,
            onChanged: (v) => edit(cup.withWater(v)),
          ),
        ),
      ],
    );
  }
}

/// What a grind fix means, in words: the number is the guess's alone
/// (the Set line under it).
class _GrindChange extends StatelessWidget {
  const _GrindChange({required this.work});

  final TasteContext work;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final grinder = work.grinder;
    if (grinder == null || work.ticks == null) {
      return Text(l10n.tasteNoGrinder, style: text.bodyLarge);
    }
    return MarkedText(
      l10n.tasteGrindBody(grinder.name),
      style: text.bodyLarge,
    );
  }
}

/// The dashed "Or" chip, as tall as the grind bubble beside it.
class _OrChip extends StatelessWidget {
  const _OrChip({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -2.5 * math.pi / 180,
    child: Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => ChunkySurface(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: double.infinity,
        shadowOffset: const Offset(3, 3),
        pressed: pressed,
        dashed: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: ExcludeSemantics(
          child: Align(
            widthFactor: 1,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: DialInFonts.display,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: DialInColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
