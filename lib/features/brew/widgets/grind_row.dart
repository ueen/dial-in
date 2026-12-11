import 'dart:async';

import 'package:dial_in/app/state/app_settings.dart';
import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/grind_guess.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/beans/widgets/bean_bar.dart';
import 'package:dial_in/features/grind/widgets/grind_panel.dart';
import 'package:dial_in/features/grind/widgets/mini_wheel.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The grind as a bubble next to Brew's method tabs (CLAUDE.md §16.5,
/// round 8): a mini wheel with the grinder's reading. Tapping it opens
/// the Grind panel as a sheet (or the bean picker, when there are no beans
/// yet).
class GrindBubble extends ConsumerWidget {
  const GrindBubble({required this.bean, super.key});

  /// `null` = without beans: the bubble asks for a bean first.
  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final grinder = ref.watch(selectedGrinderProvider);
    final bean = this.bean;
    final ready = bean != null && grinder != null;
    final title = ready ? l10n.grind(grinder.scale, grinder.position) : null;
    final semantic = switch ((bean, grinder)) {
      (null, _) => l10n.brewGrindPickBean,
      (_, null) => l10n.grindNoGrinderTitle,
      (_, final g?) => '${l10n.grind(g.scale, g.position)}, ${g.name}',
    };
    return Pressable(
      semanticLabel: '${l10n.brewGrind}: $semantic',
      onPressed: () => unawaited(_open(context, ref)),
      builder: (context, pressed) => ChunkySurface(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        radius: double.infinity,
        shadowOffset: const Offset(3, 3),
        pressed: pressed,
        padding: const EdgeInsets.fromLTRB(6, 5, 16, 5),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ready)
                MiniWheel(grinder: grinder)
              else
                const SizedBox.square(dimension: 36, child: _EmptyWheel()),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 84),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? l10n.brewGrind,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (ready)
                      Text(
                        grinder.name,
                        style: text.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
    child: const Center(child: Icon(Icons.add_rounded, size: 20)),
  );
}

/// For espresso, a guess for the current dose and ratio from the good shots
/// of this bean × grinder (§16.6, docs/adr/0009); nothing without beans or
/// a grinder, or when it is turned off in the settings.
class GrindGuess extends ConsumerWidget {
  const GrindGuess({
    required this.bean,
    required this.recipe,
    this.grinder,
    super.key,
  });

  final Bean? bean;
  final EspressoRecipe recipe;

  /// The grinder to guess for; the picked one by default (Taste & Fix
  /// passes the brew's).
  final Grinder? grinder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bean = this.bean;
    final grinder = this.grinder ?? ref.watch(selectedGrinderProvider);
    final on = ref.watch(grindGuessOnProvider);
    if (!on || bean == null || grinder == null) return const _Appear(null);
    return _GuessLine(bean: bean, grinder: grinder, recipe: recipe);
  }
}

/// Grows [child] in and shrinks it out (nothing when `null`), so the
/// guess line below the recipe slides in without moving it.
class _Appear extends StatelessWidget {
  const _Appear(this.child);

  final Widget? child;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: _duration,
    curve: Curves.easeOutCubic,
    alignment: Alignment.topCenter,
    child: AnimatedSwitcher(
      duration: _duration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child:
          child ??
          const SizedBox(key: ValueKey('none'), width: double.infinity),
    ),
  );
}

/// "Guess for this recipe: 2.1 · from your good shot at 17 g → 34 g" with
/// a round "Set" button to turn the grinder there.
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
    if (guess == null) return const _Appear(null);
    final source = switch (guess.basis) {
      GuessBasis.model => l10n.brewGuessFrom(
        l10n.recipeSummary(guess.reference.recipe),
      ),
      GuessBasis.learned => l10n.brewGuessLearned,
    };
    return _Appear(
      Padding(
        key: const ValueKey('guess'),
        padding: const EdgeInsets.only(top: 10),
        child: GrindSetLine(
          grinder: grinder,
          ticks: guess.ticks,
          title: l10n.brewGuess(l10n.grind(grinder.scale, guess.ticks)),
          source: source,
        ),
      ),
    );
  }
}

/// A suggested setting with a round Set button that turns the grinder
/// there (a check once it is there). Brew's guess and the Fix card share it.
class GrindSetLine extends ConsumerWidget {
  const GrindSetLine({
    required this.grinder,
    required this.ticks,
    required this.title,
    this.source,
    super.key,
  });

  final Grinder grinder;
  final int ticks;
  final String title;
  final String? source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final source = this.source;
    final onIt = ticks == grinder.scale.snap(grinder.position);
    return Row(
      children: [
        const Icon(Icons.auto_awesome_rounded, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: title, style: text.titleSmall),
                if (source != null)
                  TextSpan(text: ' · $source', style: text.bodySmall),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        RoundIconButton(
          icon: onIt ? Icons.check_rounded : Icons.adjust_rounded,
          label: onIt ? l10n.brewOnGuess : l10n.grindApplySuggestion,
          size: 40,
          color: onIt ? null : DialInColors.yellow,
          onPressed: onIt
              ? () {}
              : () => unawaited(
                  ref
                      .read(grinderRepositoryProvider)
                      .setPosition(grinder.id, ticks),
                ),
        ),
      ],
    );
  }
}
