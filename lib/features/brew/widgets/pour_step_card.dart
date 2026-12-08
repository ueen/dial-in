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
/// do now ("Pulse 2 — pour to 150 g by 0:45"), a countdown ring, a preview
/// of the next step, and the guide's controls.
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

  String _doThis(AppLocalizations l10n, Pour p) => p.kind.addsWater
      ? l10n.filterPourTo(p.toGrams)
      : l10n.pourKindName(p.kind);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final pours = recipe.pours;
    final finish = Duration(seconds: recipe.finishSeconds);

    final String title;
    final String headline;
    String? detail;
    var nextIndex = -1;
    switch (guide.phase) {
      case GuidePhase.ready:
        title = l10n.filterReady;
        headline = pours.isEmpty
            ? l10n.filterDrawdown
            : '${l10n.pourName(recipe, 0)} · ${_doThis(l10n, pours.first)}';
        detail = l10n.filterReadyHint;
        nextIndex = 1;
      case GuidePhase.waiting:
        title = l10n.filterWaiting;
        headline = pours.isEmpty
            ? l10n.filterDrawdown
            : '${l10n.pourName(recipe, 0)} · ${_doThis(l10n, pours.first)}';
        nextIndex = 1;
      case GuidePhase.step:
        final p = guide.current!;
        title = l10n.pourName(recipe, guide.index);
        headline = _doThis(l10n, p);
        detail = [
          if (p.kind.addsWater) l10n.filterBy(clockText(guide.stepEnd)),
          ?p.note,
        ].join(' · ');
        nextIndex = guide.index + 1;
      case GuidePhase.pause:
        // The short step is done: the next one is what matters now.
        final n = guide.next!;
        title = l10n.filterWait;
        headline =
            '${l10n.pourName(recipe, guide.index + 1)} · ${_doThis(l10n, n)}';
        detail = l10n.filterAt(clockText(guide.stepEnd));
        nextIndex = guide.index + 2;
      case GuidePhase.drawdown:
        title = l10n.filterRecipeName(recipe);
        headline = l10n.filterDrawdown;
        detail = l10n.filterDrawdownHint(clockText(finish));
      case GuidePhase.done:
        title = l10n.filterRecipeName(recipe);
        headline = l10n.filterFinished;
    }

    final String? next;
    if (nextIndex > 0 && nextIndex < pours.length) {
      final p = pours[nextIndex];
      final name = l10n.pourName(recipe, nextIndex);
      next = l10n.filterNext(
        clockText(Duration(seconds: p.atSeconds)),
        p.kind.addsWater ? l10n.filterStepTo(name, p.toGrams) : name,
      );
    } else if (guide.phase == GuidePhase.step ||
        guide.phase == GuidePhase.pause) {
      next = l10n.filterNextDrawdown;
    } else {
      next = null;
    }

    final ringTime = switch (guide.phase) {
      GuidePhase.ready => finish,
      GuidePhase.done => Duration.zero,
      _ => guide.stepLeft,
    };

    return ChunkyCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.labelLarge),
                      const SizedBox(height: 2),
                      Text(headline, style: text.headlineSmall),
                      if (detail != null && detail.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(detail, style: text.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: l10n.filterStepLeft(countdown(ringTime)),
                child: CountdownRing(
                  progress: guide.phase == GuidePhase.ready
                      ? 0
                      : guide.stepProgress,
                  label: countdown(ringTime),
                  done: guide.isDone,
                ),
              ),
            ],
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
                    next,
                    style: text.bodyMedium?.copyWith(
                      color: DialInColors.caramel,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${clockText(guide.elapsed)} / ${clockText(finish)}',
                  style: text.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (!timer.isIdle && !timer.isRunning) ...[
                StepButton(
                  icon: Icons.restart_alt_rounded,
                  label: l10n.brewTimerReset,
                  onStep: onReset,
                ),
                const SizedBox(width: 8),
              ],
              if (!guide.isDone)
                ChunkyButton(
                  label: timer.isRunning
                      ? l10n.filterPause
                      : timer.isIdle
                      ? l10n.filterStart
                      : l10n.filterResume,
                  color: timer.isRunning
                      ? DialInColors.orange
                      : DialInColors.yellow,
                  leading: Icon(
                    timer.isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  onPressed: timer.isRunning ? onPause : onStart,
                ),
            ],
          ),
        ],
      ),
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
                ? const Icon(
                    Icons.check_rounded,
                    size: 36,
                    color: DialInColors.ink,
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontFamily: DialInFonts.display,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: DialInColors.ink,
                      fontFeatures: [FontFeature.tabularFigures()],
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
    const band = 9.0;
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
