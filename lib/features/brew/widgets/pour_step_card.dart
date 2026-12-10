import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/features/brew/widgets/pour_staircase.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The big current-step card of the filter guide (CLAUDE.md §6.2): what to
/// do now, a countdown ring over the step, a preview of the next one and
/// the full-width start / pause button. It takes the height it is given.
class PourStepCard extends StatelessWidget {
  const PourStepCard({
    required this.recipe,
    required this.guide,
    required this.timer,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    super.key,
  });

  final FilterRecipe recipe;
  final GuideState guide;
  final ShotTimer timer;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  /// Countdowns round up: "0:01" until the step is really over.
  static String countdown(Duration d) =>
      clockText(Duration(seconds: (d.inMilliseconds / 1000).ceil()));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final steps = recipe.steps;
    final finish = Duration(seconds: recipe.totalSeconds);

    final step = switch (guide.phase) {
      GuidePhase.ready => steps.firstOrNull,
      GuidePhase.step => guide.current,
      GuidePhase.done => null,
    };
    final title = switch (guide.phase) {
      GuidePhase.ready => l10n.filterReady,
      GuidePhase.step => l10n.filterStepOf(guide.index + 1, steps.length),
      GuidePhase.done => recipe.title,
    };
    final headline = step == null
        ? l10n.filterFinished
        : recipe.fill(step.text);
    final to = step?.toGrams;
    final showTo = to != null && !FilterRecipe.hasAmount(step!.text);
    final next = guide.phase == GuidePhase.step ? guide.next : null;
    final ringTime = switch (guide.phase) {
      GuidePhase.ready => Duration(seconds: step?.seconds ?? 0),
      GuidePhase.step => guide.stepLeft,
      GuidePhase.done => Duration.zero,
    };

    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.labelLarge)),
              Text(
                '${clockText(guide.elapsed)} / ${clockText(finish)}',
                style: text.titleMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        headline,
                        style: text.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                if (showTo) ...[
                  const SizedBox(height: 6),
                  _ToPill(label: l10n.filterToGrams(to)),
                ],
                if (guide.phase == GuidePhase.ready) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.filterReadyHint,
                    style: text.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 12),
                Flexible(
                  flex: 3,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final size = math
                          .min(box.maxWidth, box.maxHeight)
                          .clamp(64.0, 200.0);
                      return Semantics(
                        label: l10n.filterStepLeft(countdown(ringTime)),
                        child: CountdownRing(
                          progress: guide.phase == GuidePhase.step
                              ? guide.stepProgress
                              : 0,
                          label: countdown(ringTime),
                          done: guide.isDone,
                          size: size,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.subdirectory_arrow_right_rounded,
                  size: 18,
                  color: DialInColors.caramel,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    l10n.filterNext(
                      clockText(guide.stepEnd),
                      recipe.fill(next.text),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(
                      color: DialInColors.caramel,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!guide.isDone) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (!timer.isIdle && !timer.isRunning) ...[
                  StepButton(
                    icon: Icons.restart_alt_rounded,
                    label: l10n.brewTimerReset,
                    onStep: onReset,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ChunkyButton(
                    label: timer.isRunning
                        ? l10n.filterPause
                        : timer.isIdle
                        ? l10n.filterStart
                        : l10n.filterResume,
                    color: timer.isRunning
                        ? DialInColors.orange
                        : DialInColors.yellow,
                    size: ChunkyButtonSize.large,
                    expand: true,
                    leading: Icon(
                      timer.isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    onPressed: timer.isRunning ? onPause : onStart,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "to 150 g": the water to reach when the step's text doesn't say.
class _ToPill extends StatelessWidget {
  const _ToPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: DialInColors.yellow,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: DialInColors.ink, width: 2),
      ),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// A satin disc with the time left in the step, and a water arc that
/// shrinks as the step runs out.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    required this.progress,
    required this.label,
    this.done = false,
    this.size = 84,
    super.key,
  });

  /// 0 → 1 over the step.
  final double progress;
  final String label;
  final bool done;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(progress: progress, done: done),
        child: Center(
          child: ExcludeSemantics(
            child: done
                ? Icon(
                    Icons.check_rounded,
                    size: size * 0.42,
                    color: DialInColors.ink,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontFamily: DialInFonts.display,
                      fontWeight: FontWeight.w800,
                      fontSize: math.max(20, size * 0.2),
                      color: DialInColors.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.done});

  final double progress;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 3;
    final band = math.max(9, size.shortestSide * 0.09).toDouble();
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Hard offset shadow, the satin disc, its outline.
    canvas
      ..drawCircle(
        c + const Offset(2.5, 2.5),
        r,
        Paint()..color = DialInColors.ink,
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.5),
            radius: 1.1,
            colors: [
              Colors.white,
              if (done) DialInColors.lime else DialInColors.cream,
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );

    // What is left of the step, counting down clockwise from the top.
    final left = done ? 0.0 : 1 - progress.clamp(0.0, 1.0);
    final arcRect = Rect.fromCircle(center: c, radius: r - band / 2 - 1);
    canvas.drawCircle(
      c,
      r - band / 2 - 1,
      Paint()
        ..color = DialInColors.water.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = band,
    );
    if (left > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * left,
        false,
        Paint()
          ..color = DialInColors.water
          ..style = PaintingStyle.stroke
          ..strokeWidth = band
          ..strokeCap = StrokeCap.butt,
      );
    }
    canvas
      ..drawCircle(c, r, ink)
      ..drawCircle(c, r - band - 2, ink..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.done != done;
}
