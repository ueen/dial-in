import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/core/widgets/selector_bar.dart';
import 'package:dial_in/data/services/brew_cues.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/filter_draft.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/features/brew/espresso_controller.dart';
import 'package:dial_in/features/brew/filter_controller.dart';
import 'package:dial_in/features/brew/widgets/grind_row.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/features/brew/widgets/pour_step_card.dart';
import 'package:dial_in/features/brew/widgets/recipe_editor_sheet.dart';
import 'package:dial_in/features/brew/widgets/recipe_library_sheet.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Filter in Brew (CLAUDE.md §6.2): the grind, the recipe (from the
/// library, editable), dose and ratio, the staircase and the step card.
///
/// While the guide runs, a 100 ms ticker repaints and watches for a new
/// step (chime + buzz); the screen stays on. The time itself always comes
/// from the start timestamp, so a late tick never puts the guide behind.
class FilterBody extends ConsumerStatefulWidget {
  const FilterBody({required this.bean, super.key});

  final Bean? bean;

  @override
  ConsumerState<FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends ConsumerState<FilterBody> {
  late final BrewCues _cues;
  Timer? _ticker;
  bool _awake = false;

  /// The step the guide was on at the last tick (−1: not started).
  int _lastIndex = -1;

  FilterControllerProvider get _provider =>
      filterControllerProvider(widget.bean?.id);

  @override
  void initState() {
    super.initState();
    _cues = ref.read(brewCuesProvider);
    _sync(ref.read(_provider));
  }

  @override
  void didUpdateWidget(FilterBody old) {
    super.didUpdateWidget(old);
    if (old.bean?.id != widget.bean?.id) {
      _lastIndex = -1;
      _sync(ref.read(_provider));
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (_awake) _cues.keepAwake(on: false);
    super.dispose();
  }

  void _sync(FilterDraft draft) {
    final running = draft.timer.isRunning;
    if (draft.timer.isIdle) _lastIndex = -1;
    if (running) {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 100), _tick);
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    if (running != _awake) {
      _awake = running;
      _cues.keepAwake(on: running);
    }
  }

  void _tick(Timer _) {
    if (!mounted) return;
    final draft = ref.read(_provider);
    final guide = draft.guide(ref.read(clockProvider)());
    if (guide.index != _lastIndex) {
      _lastIndex = guide.index;
      if (guide.isDone) {
        _cues.done();
        // Stops the clock at the finish, so the brew records its time.
        ref.read(_provider.notifier).pause();
      } else if (guide.index >= 0) {
        _cues.step();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bean = widget.bean;
    ref.listen(_provider, (_, next) => _sync(next));
    final draft = ref.watch(_provider);
    final controller = ref.read(_provider.notifier);
    final recipe = draft.recipe;
    final now = ref.watch(clockProvider)();
    final guide = draft.guide(now);
    final idle = draft.timer.isIdle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrindRow(bean: bean),
        const SizedBox(height: 12),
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
        if (idle) ...[
          const SizedBox(height: 12),
          _DoseRatioRow(
            recipe: recipe,
            onDose: controller.setDose,
            onRatio: controller.setRatio,
          ),
        ],
        const SizedBox(height: 12),
        ChunkyCard(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: PourStaircase(
            recipe: recipe,
            elapsed: idle ? null : guide.elapsed,
          ),
        ),
        const SizedBox(height: 12),
        PourStepCard(
          recipe: recipe,
          guide: guide,
          timer: draft.timer,
          onStart: controller.start,
          onPause: controller.pause,
          onReset: controller.reset,
        ),
      ],
    );
  }
}

/// Coffee and ratio side by side; the water follows.
class _DoseRatioRow extends StatelessWidget {
  const _DoseRatioRow({
    required this.recipe,
    required this.onDose,
    required this.onRatio,
  });

  final FilterRecipe recipe;
  final ValueChanged<int> onDose;
  final ValueChanged<int> onRatio;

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
            l10n.brewRatio,
            NumberStepper(
              value: recipe.ratioX10 ~/ 5,
              min: FilterRecipe.minRatioX10 ~/ 5,
              max: FilterRecipe.maxRatioX10 ~/ 5,
              format: (v) => l10n.brewRatioValue(l10n.tenths(v * 5)),
              semanticLabel: l10n.brewRatio,
              onChanged: (v) => onRatio(v * 5),
            ),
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
