import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The filter recipe as one staircase (CLAUDE.md §6.2): the water in the
/// brewer over time, rising over each step that pours. While brewing, a
/// playhead moves along it, the coffee behind it fills in and its top
/// ripples.
class PourStaircase extends StatelessWidget {
  const PourStaircase({
    required this.recipe,
    this.elapsed,
    this.height = 150,
    super.key,
  });

  final FilterRecipe recipe;

  /// Time since the start; `null` before it.
  final Duration? elapsed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.filterChartLabel(
        recipe.steps.length,
        recipe.waterG,
        clockText(Duration(seconds: recipe.totalSeconds)),
      ),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: PourStaircasePainter(
            recipe: recipe,
            elapsed: elapsed,
            textStyle: Theme.of(context).textTheme.labelSmall!,
          ),
        ),
      ),
    );
  }
}

/// `3:05`: minutes and seconds.
String clockText(Duration d) {
  final s = d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Paints [PourStaircase]. Public for golden tests.
class PourStaircasePainter extends CustomPainter {
  PourStaircasePainter({
    required this.recipe,
    required this.textStyle,
    this.elapsed,
  });

  final FilterRecipe recipe;
  final Duration? elapsed;
  final TextStyle textStyle;

  /// The ripple on the coffee's top: height in px and length in px.
  static const _amplitude = 1.8;
  static const _wavelength = 22.0;

  /// The water level over time: (seconds, grams) corners. Each pouring
  /// step rises from the level before it to its own over its duration.
  List<Offset> get _levels {
    var level = 0.0;
    var t = 0.0;
    final points = [Offset.zero];
    for (final s in recipe.steps) {
      final end = t + s.seconds;
      final to = s.toGrams?.toDouble();
      if (to != null && to > level) {
        points
          ..add(Offset(t, level))
          ..add(Offset(end, to));
        level = to;
      }
      t = end;
    }
    return points..add(Offset(t, level));
  }

  static double _levelAt(List<Offset> levels, double t) {
    for (var i = 1; i < levels.length; i++) {
      final a = levels[i - 1];
      final b = levels[i];
      if (t <= b.dx) {
        if (b.dx == a.dx) return b.dy;
        return a.dy + (b.dy - a.dy) * ((t - a.dx) / (b.dx - a.dx));
      }
    }
    return levels.last.dy;
  }

  TextPainter _text(String s, {Color color = DialInColors.ink}) => TextPainter(
    text: TextSpan(
      text: s,
      style: textStyle.copyWith(
        color: color,
        fontFamily: DialInFonts.display,
        fontWeight: FontWeight.w800,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const top = 18.0;
    const bottomPad = 18.0;
    const side = 6.0;
    final plot = Rect.fromLTRB(
      side,
      top,
      size.width - side,
      size.height - bottomPad,
    );
    final finish = math.max(1, recipe.totalSeconds).toDouble();
    final water = math.max(1, recipe.waterG).toDouble();
    final levels = _levels;
    double yOf(double grams) => plot.bottom - grams / water * plot.height;
    double tOf(double x) => (x - plot.left) / plot.width * finish;

    final elapsed = this.elapsed;
    final now = elapsed == null
        ? null
        : math.min(elapsed.inMilliseconds / 1000, finish);
    // The ripple drifts while the clock runs and stands still otherwise.
    final phase = (elapsed?.inMilliseconds ?? 0) / 1000 * 2.4;

    // The top of the coffee, sampled every few px: the level plus a small
    // ripple that fades out towards the bottom.
    final line = Path();
    for (var x = plot.left; ; x = math.min(x + 3, plot.right)) {
      final level = _levelAt(levels, tOf(x));
      final y = yOf(level);
      final damp = math.min(1, (plot.bottom - y) / 6);
      final wave =
          math.sin((x - plot.left) / _wavelength * 2 * math.pi - phase) *
          _amplitude *
          damp;
      if (x == plot.left) {
        line.moveTo(x, y + wave);
      } else {
        line.lineTo(x, y + wave);
      }
      if (x >= plot.right) break;
    }
    final area = Path.from(line)
      ..lineTo(plot.right, plot.bottom)
      ..lineTo(plot.left, plot.bottom)
      ..close();

    // The target water level, faint, so the last step has something to
    // reach for.
    canvas
      ..drawLine(
        plot.topLeft,
        plot.topRight,
        Paint()
          ..color = DialInColors.ink.withValues(alpha: 0.12)
          ..strokeWidth = 1,
      )
      // The planned brew, then what has been poured so far.
      ..drawPath(
        area,
        Paint()..color = DialInColors.roast.withValues(alpha: 0.22),
      );
    if (now != null) {
      final x = plot.left + now / finish * plot.width;
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(plot.left, 0, x, size.height))
        ..drawPath(area, Paint()..color = DialInColors.roast)
        // A glossy band at the top of the poured coffee.
        ..drawPath(
          line,
          Paint()
            ..color = DialInColors.caramel.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeJoin = StrokeJoin.round,
        )
        ..restore();
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..color = DialInColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        plot.bottomLeft,
        plot.bottomRight,
        Paint()
          ..color = DialInColors.ink
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );

    // Where each step starts, as a tick on the time axis.
    final tick = Paint()
      ..color = DialInColors.ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < recipe.steps.length; i++) {
      final x = plot.left + recipe.startOf(i) / finish * plot.width;
      canvas.drawLine(Offset(x, plot.bottom), Offset(x, plot.bottom + 4), tick);
    }

    // Grams at the top of each rise, where there is room.
    var lastLabelRight = -double.infinity;
    for (var i = 2; i < levels.length; i += 2) {
      final v = levels[i];
      if (v.dy == levels[i - 1].dy) continue;
      final corner = Offset(plot.left + v.dx / finish * plot.width, yOf(v.dy));
      final label = _text('${v.dy.round()}');
      final x = (corner.dx - label.width / 2).clamp(
        0.0,
        size.width - label.width,
      );
      if (x < lastLabelRight + 4) continue;
      label.paint(canvas, Offset(x, corner.dy - label.height - 3));
      lastLabelRight = x + label.width;
    }

    final start = _text('0:00');
    final end = _text(clockText(Duration(seconds: recipe.totalSeconds)));
    start.paint(canvas, Offset(plot.left, plot.bottom + 4));
    end.paint(canvas, Offset(plot.right - end.width, plot.bottom + 4));

    if (now != null) {
      final x = plot.left + now / finish * plot.width;
      final knob = Offset(x, yOf(_levelAt(levels, now)));
      canvas
        ..drawLine(
          Offset(x, plot.top - 6),
          Offset(x, plot.bottom),
          Paint()
            ..color = DialInColors.ink
            ..strokeWidth = 2,
        )
        // Hard offset shadow, then the knob.
        ..drawCircle(
          knob + const Offset(1.5, 1.5),
          7,
          Paint()..color = DialInColors.ink,
        )
        ..drawCircle(knob, 7, Paint()..color = DialInColors.yellow)
        ..drawCircle(
          knob,
          7,
          Paint()
            ..color = DialInColors.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
  }

  @override
  bool shouldRepaint(PourStaircasePainter old) =>
      old.recipe != recipe ||
      old.elapsed != elapsed ||
      old.textStyle != textStyle;
}
