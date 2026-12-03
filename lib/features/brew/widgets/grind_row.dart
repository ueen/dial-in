import 'dart:async';

import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/grind_guess.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/grind/widgets/grind_panel.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The grind on top of the recipe (CLAUDE.md §16.5): a small wheel with
/// the grinder's reading. Tapping it opens the Grind panel as a sheet.
///
/// For espresso, a guess for the current dose and ratio follows from the
/// bean's good shots (§16.6, docs/adr/0009).
class GrindRow extends ConsumerWidget {
  const GrindRow({required this.bean, this.recipe, super.key});

  /// `null` = without beans: the row asks for a bean first.
  final Bean? bean;

  /// The espresso recipe to guess a grind for; `null` for filter.
  final EspressoRecipe? recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final grinder = ref.watch(selectedGrinderProvider);
    final bean = this.bean;

    final Widget detail;
    if (bean == null) {
      detail = Text(l10n.brewGrindPickBean, style: text.bodyMedium);
    } else if (grinder == null) {
      detail = Text(l10n.grindNoGrinderTitle, style: text.bodyMedium);
    } else {
      detail = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.grind(grinder.scale, grinder.position),
            style: text.headlineMedium,
            maxLines: 1,
          ),
          Text(
            grinder.name,
            style: text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    final recipe = this.recipe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChunkyCard(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
          semanticLabel: l10n.brewGrind,
          onTap: () => unawaited(_open(context, ref)),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 64,
                child: grinder == null || bean == null
                    ? const _EmptyWheel()
                    : IgnorePointer(
                        child: GrinderDial(
                          grinder: grinder,
                          ticks: grinder.position,
                          onChanged: null,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.brewGrind, style: text.labelLarge),
                    detail,
                  ],
                ),
              ),
              const Icon(Icons.expand_less_rounded, color: DialInColors.ink),
            ],
          ),
        ),
        if (bean != null && grinder != null && recipe != null)
          _GuessLine(bean: bean, grinder: grinder, recipe: recipe),
      ],
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final bean = this.bean;
    if (bean == null) {
      await showBeanPicker(context, ref, beanRequired: true);
      return;
    }
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        // Its own messenger, so the panel's snackbars show above the sheet.
        child: ScaffoldMessenger(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: GrindPanel(bean: bean),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyWheel extends StatelessWidget {
  const _EmptyWheel();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: DialInColors.cream,
      border: Border.all(color: DialInColors.ink, width: 2),
    ),
    child: const Center(child: Icon(Icons.add_rounded)),
  );
}

/// "Guess for this recipe: 2.1 · from your good shot at 17 g → 34 g" with
/// "Set" to turn the grinder there.
class _GuessLine extends ConsumerWidget {
  const _GuessLine({
    required this.bean,
    required this.grinder,
    required this.recipe,
  });

  final Bean bean;
  final Grinder grinder;
  final EspressoRecipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final good =
        ref
            .watch(
              goodBrewsProvider(
                beanId: bean.id,
                grinderId: grinder.id,
                method: BrewMethod.espresso,
              ),
            )
            .value ??
        const <Brew>[];
    final guess = guessGrind(
      scale: grinder.scale,
      goodShots: good,
      doseDg: recipe.doseDg,
      ratioX10: recipe.ratioX10,
    );
    if (guess == null) return const SizedBox.shrink();
    final onGuess = guess.ticks == grinder.scale.snap(grinder.position);
    final source = switch (guess.basis) {
      GuessBasis.model => l10n.brewGuessFrom(
        l10n.recipeSummary(guess.reference.recipe),
      ),
      GuessBasis.learned => l10n.brewGuessLearned,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.brewGuess(
                      l10n.grind(grinder.scale, guess.ticks),
                    ),
                    style: text.titleSmall,
                  ),
                  TextSpan(text: ' · $source', style: text.bodySmall),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onGuess)
            Semantics(
              label: l10n.brewOnGuess,
              child: const Icon(Icons.check_rounded),
            )
          else
            TextButton(
              onPressed: () => unawaited(
                ref
                    .read(grinderRepositoryProvider)
                    .setPosition(grinder.id, guess.ticks),
              ),
              child: Text(l10n.grindApplySuggestion),
            ),
        ],
      ),
    );
  }
}
