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
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor.dart';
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
    this.note,
    super.key,
  });

  final TasteContext work;
  final TasteFix fix;
  final Bean? bean;

  /// The cell picked: the card wears its colour and its words ("Bitter but
  /// hollow"), the table it came from beside them.
  final Taste? taste;

  /// The other way to the cup (the dose alternative, or back to the fix),
  /// offered as an "Or" chip that swaps to it.
  final TasteFix? other;
  final VoidCallback? onOther;

  /// The next shot, for a yield fix or the dose alternative (espresso).
  final EspressoDraft? shot;
  final ValueChanged<EspressoDraft>? onShot;

  /// The note for the next brew, under a line at the bottom.
  final Widget? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final tip = fix.tip;
    final sweet = fix.action == FixAction.sweetSpot;
    final grinder = work.grinder;
    final target = work.grindAfter(fix);
    final shot = this.shot;
    final other = this.other;
    final grindChange = fix.action.changesGrind;
    final orChip = other == null
        ? null
        : _OrChip(
            label: l10n.tasteOr(l10n.fixActionName(other.action)),
            onPressed: onOther,
          );
    return ChunkyCard(
      color: switch (taste) {
        _ when sweet => DialInColors.yellow,
        final CupTaste t => tasteTint(context, t),
        _ => null,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  switch (taste) {
                    final CupTaste t => l10n.tasteFeel(work.method, t),
                    Channeling() => l10n.tasteChanneling,
                    null => _source(l10n),
                  },
                  style: text.titleSmall,
                ),
              ),
              if (taste != null) ...[
                const SizedBox(width: 8),
                Text(
                  _source(l10n),
                  style: text.labelMedium?.copyWith(
                    color: DialInColors.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ],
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
              height: 28,
              thickness: 1.5,
              color: DialInColors.ink.withValues(alpha: 0.18),
            ),
            note!,
          ],
        ],
      ),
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

extension on FixCard {
  /// Which table the fix came from: `Espresso · Turbo`, `Filter · V60`, or
  /// just the method without a brew.
  String _source(AppLocalizations l10n) {
    final method = l10n.methodName(work.method);
    final preset = work.preset;
    final recipe = switch (work.brew) {
      final b? when b.filter != null => b.filter!.title,
      _ when preset != null => l10n.presetName(preset),
      _ => null,
    };
    return recipe == null ? method : l10n.tasteFixFor(method, recipe);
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
