import 'dart:async';

import 'package:dial_in/app/router.dart';
import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor_sheet.dart';
import 'package:dial_in/features/brew/widgets/recipe_library_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Filter in Brew (CLAUDE.md §6.2): the recipe (from the library,
/// editable), coffee and water, and the recipe's staircase as a preview.
/// The Brew button opens the guide full screen (FilterGuideScreen).
class FilterBody extends ConsumerWidget {
  const FilterBody({required this.bean, super.key});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bean = this.bean;
    final provider = filterControllerProvider(bean?.id);
    final draft = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final recipe = draft.recipe;
    // A brew in progress keeps its recipe until it is reset or saved.
    final idle = draft.timer.isIdle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectorBar(
          leading: const RecipeBadge(),
          label: l10n.filterRecipe,
          title: l10n.filterRecipeName(recipe),
          detail: l10n.filterRecipeSummary(recipe),
          onPressed: idle
              ? () => unawaited(showRecipeLibrary(context, bean: bean))
              : null,
          trailing: IconButton(
            tooltip: l10n.filterEditRecipe,
            icon: const Icon(Icons.tune_rounded, color: DialInColors.ink),
            onPressed: idle
                ? () => unawaited(showRecipeEditor(context, bean: bean))
                : null,
          ),
        ),
        const SizedBox(height: 12),
        if (idle)
          _DoseWaterRow(
            recipe: recipe,
            onDose: controller.setDose,
            onWater: controller.setWater,
          )
        else
          Text(
            l10n.filterInProgress,
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 12),
        ChunkyCard(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: PourStaircase(recipe: recipe),
        ),
      ],
    );
  }
}

/// Brew's bottom for filter: opens the guide, or goes back to a brew that
/// is still running.
class FilterBrewButton extends ConsumerWidget {
  const FilterBrewButton({required this.bean, super.key});

  final Bean? bean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final idle = ref.watch(filterControllerProvider(bean?.id)).timer.isIdle;
    return ChunkyButton(
      label: idle ? l10n.filterBrew : l10n.filterBackToBrew,
      size: ChunkyButtonSize.large,
      expand: true,
      leading: const Icon(Icons.play_arrow_rounded),
      onPressed: () => unawaited(context.push(Routes.filterGuide)),
    );
  }
}

/// Coffee and water side by side; the pours follow the water.
class _DoseWaterRow extends StatelessWidget {
  const _DoseWaterRow({
    required this.recipe,
    required this.onDose,
    required this.onWater,
  });

  final FilterRecipe recipe;
  final ValueChanged<int> onDose;
  final ValueChanged<int> onWater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget field(String label, Widget stepper) => Column(
      children: [
        Text(label, style: text.labelMedium),
        const SizedBox(height: 4),
        FittedBox(child: stepper),
      ],
    );
    return Row(
      children: [
        Expanded(
          child: field(
            l10n.filterCoffee,
            NumberStepper(
              value: recipe.doseDg ~/ 5,
              min: FilterRecipe.minDoseDg ~/ 5,
              max: FilterRecipe.maxDoseDg ~/ 5,
              format: (v) => l10n.brewGrams(l10n.tenths(v * 5)),
              semanticLabel: l10n.filterCoffee,
              onChanged: (v) => onDose(v * 5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: field(
            l10n.filterWater,
            waterStepper(l10n, recipe.waterG, onWater),
          ),
        ),
      ],
    );
  }
}

/// A little water staircase in a disc: the filter recipe's icon.
class RecipeBadge extends StatelessWidget {
  const RecipeBadge({
    this.size = 40,
    this.color = DialInColors.water,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _BadgePainter(color)),
  );
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    final r = s / 2 - 1.5;
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawCircle(c, r, Paint()..color = DialInColors.cream);
    final u = s / 10;
    final stairs = Path()
      ..moveTo(2 * u, 7.5 * u)
      ..lineTo(3.5 * u, 7.5 * u)
      ..lineTo(4 * u, 5.5 * u)
      ..lineTo(5.5 * u, 5.5 * u)
      ..lineTo(6 * u, 3.2 * u)
      ..lineTo(8 * u, 3.2 * u);
    final water = Path.from(stairs)
      ..lineTo(8 * u, 7.5 * u)
      ..close();
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)))
      ..drawPath(water, Paint()..color = color)
      ..restore()
      ..drawPath(stairs, ink)
      ..drawLine(Offset(2 * u, 7.5 * u), Offset(8 * u, 7.5 * u), ink)
      ..drawCircle(c, r, ink);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.color != color;
}
