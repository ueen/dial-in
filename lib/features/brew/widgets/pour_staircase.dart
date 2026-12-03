import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The filter recipe as one staircase (CLAUDE.md §6.2): water in the
/// brewer over time, each pour a step. While brewing, a playhead moves
/// along it and the water behind it fills in.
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
        recipe.pours.length,
        recipe.waterG,
        clockText(Duration(seconds: recipe.finishSeconds)),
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

  /// The longest a pour's riser is drawn, in seconds.
  static const _maxRamp = 10.0;

  /// The water level over time: (seconds, grams) corners of the stairs.
  List<Offset> get _levels {
    final pours = recipe.pours;
    final finish = recipe.finishSeconds.toDouble();
    var level = 0.0;
    final points = [Offset.zero];
    for (var i = 0; i < pours.length; i++) {
      final p = pours[i];
      if (!p.kind.addsWater || p.toGrams <= level) continue;
      final at = p.atSeconds.toDouble();
      final until = i + 1 < pours.length
          ? pours[i + 1].atSeconds.toDouble()
          : finish;
      final ramp = math.min(_maxRamp, math.max(1, (until - at) / 2));
      points
        ..add(Offset(at, level))
        ..add(Offset(at + ramp, p.toGrams.toDouble()));
      level = p.toGrams.toDouble();
    }
    return points..add(Offset(finish, level));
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
    final finish = math.max(1, recipe.finishSeconds).toDouble();
    final water = math.max(1, recipe.waterG).toDouble();
    Offset at(Offset v) => Offset(
      plot.left + v.dx / finish * plot.width,
      plot.bottom - v.dy / water * plot.height,
    );

    final levels = _levels;
    final line = Path()..moveTo(at(levels.first).dx, at(levels.first).dy);
    for (final v in levels.skip(1)) {
      final p = at(v);
      line.lineTo(p.dx, p.dy);
    }
    final area = Path.from(line)
      ..lineTo(plot.right, plot.bottom)
      ..lineTo(plot.left, plot.bottom)
      ..close();

    // The target water level, faint, so the last step has something to
    // reach for.
    final guide = Paint()
      ..color = DialInColors.ink.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    canvas
      ..drawLine(plot.topLeft, plot.topRight, guide)
      // The planned water, then what has been poured so far.
      ..drawPath(
        area,
        Paint()..color = DialInColors.water.withValues(alpha: 0.28),
      );
    final elapsed = this.elapsed;
    final now = elapsed == null
        ? null
        : math.min(elapsed.inMilliseconds / 1000, finish);
    if (now != null) {
      final x = plot.left + now / finish * plot.width;
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(plot.left, 0, x, size.height))
        ..drawPath(area, Paint()..color = DialInColors.water)
        // A glossy band at the top of the poured water.
        ..drawPath(
          line,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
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

    // Grams at each step's top, where there is room.
    var lastLabelRight = -double.infinity;
    for (var i = 2; i < levels.length; i += 2) {
      final corner = at(levels[i]);
      final label = _text('${levels[i].dy.round()}');
      final x = (corner.dx - label.width / 2).clamp(
        0.0,
        size.width - label.width,
      );
      if (x < lastLabelRight + 4) continue;
      label.paint(canvas, Offset(x, corner.dy - label.height - 2));
      lastLabelRight = x + label.width;
    }

    // Steps without water (stir, swirl, press, release) as dots on the line.
    for (final p in recipe.pours.where((p) => !p.kind.addsWater)) {
      final t = p.atSeconds.toDouble();
      final c = at(Offset(t, _levelAt(levels, t)));
      canvas
        ..drawCircle(c, 5, Paint()..color = DialInColors.cream)
        ..drawCircle(
          c,
          5,
          Paint()
            ..color = DialInColors.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }

    final start = _text('0:00');
    final end = _text(clockText(Duration(seconds: recipe.finishSeconds)));
    start.paint(canvas, Offset(plot.left, plot.bottom + 3));
    end.paint(canvas, Offset(plot.right - end.width, plot.bottom + 3));

    if (now != null) {
      final x = plot.left + now / finish * plot.width;
      final knob = Offset(x, at(Offset(now, _levelAt(levels, now))).dy);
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
