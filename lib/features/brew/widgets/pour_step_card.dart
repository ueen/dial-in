import 'dart:async';
import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_button.dart';
import 'package:dial_in/core/widgets/chunky_card.dart';
import 'package:dial_in/core/widgets/number_stepper.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/pour_guide.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The big current-step card of the filter guide (CLAUDE.md §6.2): what to
/// do now, the time left as a big number, a preview of the next step and
/// the full-width start / pause button. The step's progress is water
/// filling the card from the top; at the next step it flushes out at the
/// bottom. After the last step the card stays full until "Drained". It
/// takes the height it is given.
class PourStepCard extends StatelessWidget {
  const PourStepCard({
    required this.recipe,
    required this.guide,
    required this.timer,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    this.gettingReady = false,
    this.readyFading = false,
    super.key,
  });

  /// The short lead-in after Brew: "Get ready" and the first step, no
  /// clock yet. It fades out ([readyFading]); once it is gone the running
  /// step and the clock fade in, so the start is plain to see.
  final bool gettingReady;

  /// The lead-in's last moment: "Get ready" fading out.
  final bool readyFading;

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
      GuidePhase.draining || GuidePhase.done => null,
    };
    final title = switch (guide.phase) {
      GuidePhase.ready => l10n.filterReady,
      GuidePhase.step => l10n.filterStepOf(guide.index + 1, steps.length),
      GuidePhase.draining => l10n.guideDrawdown,
      GuidePhase.done => recipe.title,
    };
    final headline = switch (guide.phase) {
      GuidePhase.draining => l10n.guideDrainedHint,
      GuidePhase.done => l10n.filterFinished,
      _ => step == null ? '' : recipe.fill(step.text),
    };
    final to = step?.toGrams;
    final showTo = to != null && !FilterRecipe.hasAmount(step!.text);
    final next = guide.phase == GuidePhase.step ? guide.next : null;
    final big = switch (guide.phase) {
      GuidePhase.ready => countdown(Duration(seconds: step?.seconds ?? 0)),
      GuidePhase.step => countdown(guide.stepLeft),
      GuidePhase.draining => '+${clockText(guide.overtime)}',
      GuidePhase.done => clockText(guide.elapsed),
    };
    // Water in the card: the step's share, full while draining.
    final level = switch (guide.phase) {
      GuidePhase.ready || GuidePhase.done => 0.0,
      GuidePhase.step => guide.stepProgress,
      GuidePhase.draining => 1.0,
    };
    final controls =
        guide.phase == GuidePhase.ready || guide.phase == GuidePhase.step;

    return ChunkyCard(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Positioned.fill(
                // Draining keeps the last step's water; Drained flushes it.
                child: PourFlush(
                  level: level,
                  step: switch (guide.phase) {
                    GuidePhase.draining => steps.length - 1,
                    GuidePhase.done => -2,
                    _ => guide.index,
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The step and the clock appear when the brew starts.
                    AnimatedOpacity(
                      opacity: gettingReady ? 0 : 1,
                      duration: gettingReady
                          ? Duration.zero
                          : const Duration(milliseconds: 450),
                      curve: Curves.easeOut,
                      child: Row(
                        children: [
                          Expanded(child: Text(title, style: text.labelLarge)),
                          Text(
                            '${clockText(guide.elapsed)} / '
                            '${clockText(finish)}',
                            style: text.titleMedium?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 450),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        layoutBuilder: (current, previous) => Stack(
                          fit: StackFit.expand,
                          children: [...previous, ?current],
                        ),
                        child: gettingReady
                            ? _GetReady(
                                key: const ValueKey('ready'),
                                fading: readyFading,
                                first: step == null
                                    ? ''
                                    : recipe.fill(step.text),
                              )
                            : LayoutBuilder(
                                key: const ValueKey('steps'),
                                builder: (context, box) => Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _StepText(
                                      headline,
                                      style: text.headlineSmall!,
                                      room: box.maxHeight * 0.55,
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
                                    const SizedBox(height: 8),
                                    Flexible(
                                      flex: 3,
                                      child: Semantics(
                                        label: guide.phase == GuidePhase.step
                                            ? l10n.filterStepLeft(big)
                                            : big,
                                        child: ExcludeSemantics(
                                          child: FittedBox(
                                            child: Text(
                                              big,
                                              style: const TextStyle(
                                                fontFamily: DialInFonts.display,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 72,
                                                height: 1,
                                                color: DialInColors.ink,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    if (next != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.subdirectory_arrow_right_rounded,
                              size: 22,
                              color: DialInColors.caramel,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              recipe.fill(next.text),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                color: DialInColors.caramel,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (controls) ...[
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The lead-in after Brew: "Get ready" big, the first step under it.
class _GetReady extends StatelessWidget {
  const _GetReady({required this.first, this.fading = false, super.key});

  final String first;

  /// Fading out: the brew starts once it is gone.
  final bool fading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return AnimatedOpacity(
      opacity: fading ? 0 : 1,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeIn,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.guideGetReady,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: DialInFonts.display,
                fontWeight: FontWeight.w800,
                fontSize: 44,
                height: 1.05,
                color: DialInColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            first,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(color: DialInColors.caramel),
          ),
        ],
      ),
    );
  }
}

/// The step's instruction at full size for up to four lines; a longer one
/// gets smaller until it fits that room, so it can always be read whole.
class _StepText extends StatelessWidget {
  const _StepText(this.text, {required this.style, required this.room});

  final String text;
  final TextStyle style;

  /// The most height the card can spare for it.
  final double room;

  static const _lines = 4;
  static const _minSize = 13.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        final base = style.fontSize ?? 24;
        TextPainter paint(String t, double size) => TextPainter(
          text: TextSpan(
            text: t,
            style: style.copyWith(fontSize: size),
          ),
          textDirection: Directionality.of(context),
          textAlign: TextAlign.center,
          textScaler: scaler,
        )..layout(maxWidth: box.maxWidth);
        final four = paint(List.filled(_lines, 'Ag').join('\n'), base);
        final fits = math.min(four.height, room);
        four.dispose();
        var size = base;
        while (size > _minSize) {
          final p = paint(text, size);
          final h = p.height;
          p.dispose();
          if (h <= fits) break;
          size -= 1;
        }
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.max(fits, 0)),
          child: SingleChildScrollView(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: style.copyWith(fontSize: size),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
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

/// The step's water: it fills from the top as [level] goes 0 → 1, with a
/// gentle wave on its front. When [step] changes, the old water flushes
/// out at the bottom while the new step starts filling.
class PourFlush extends StatefulWidget {
  const PourFlush({required this.level, required this.step, super.key});

  final double level;
  final int step;

  @override
  State<PourFlush> createState() => _PourFlushState();
}

class _PourFlushState extends State<PourFlush>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flush = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  /// How full the card was when the step changed.
  double _outLevel = 0;
  late double _lastLevel = widget.level;

  @override
  void didUpdateWidget(PourFlush old) {
    super.didUpdateWidget(old);
    if (widget.step != old.step && _lastLevel > 0.02) {
      _outLevel = math.max(_lastLevel, old.level);
      unawaited(_flush.forward(from: 0));
    }
    _lastLevel = widget.level;
  }

  @override
  void dispose() {
    _flush.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flush,
      builder: (context, _) => CustomPaint(
        painter: _FlushPainter(
          level: widget.level.clamp(0.0, 1.0),
          out: _flush.isAnimating
              ? Curves.easeIn.transform(_flush.value)
              : null,
          outLevel: _outLevel,
        ),
      ),
    );
  }
}

class _FlushPainter extends CustomPainter {
  const _FlushPainter({
    required this.level,
    required this.out,
    required this.outLevel,
  });

  final double level;

  /// 0 → 1 while the last step's water leaves; `null` when it is gone.
  final double? out;
  final double outLevel;

  static const _amp = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final water = Paint()..color = DialInColors.water.withValues(alpha: 0.32);
    final out = this.out;
    if (out != null) {
      // The old water slides down and out of the card.
      final h = outLevel * size.height;
      final top = out * size.height;
      canvas.drawPath(_body(size, top, top + h + _amp * 2), water);
    }
    if (level > 0) {
      canvas.drawPath(_body(size, 0, level * (size.height + _amp * 2)), water);
    }
  }

  /// Water from [top] down to a wavy front at [bottom].
  Path _body(Size size, double top, double bottom) {
    final path = Path()
      ..moveTo(0, top)
      ..lineTo(size.width, top);
    const waves = 2.5;
    for (var x = size.width; x >= 0; x -= 4) {
      final y =
          bottom - _amp + _amp * math.sin(x / size.width * waves * 2 * math.pi);
      path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_FlushPainter old) =>
      old.level != level || old.out != out || old.outLevel != outLevel;
}
