import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// One turn of the dial unrolled into a straight line (CLAUDE.md §12.2):
/// big numbers, a small `.1 .2` label for each click in between, a faded
/// stretch below zero when the dial can go negative, and what happens after
/// the last number (the next turn, or a stop).
class GrinderRuler extends StatelessWidget {
  const GrinderRuler({required this.scale, this.highlight, super.key});

  final GrinderScale scale;

  /// A click to mark (e.g. the preview dial's position), if on this turn.
  final int? highlight;

  static const height = 92.0;

  double get _spacing => scale.stepsPerNumber == 1 ? 34 : 28;

  /// Clicks shown below zero: one number's worth, at least three.
  int get _below => scale.allowNegative
      ? (scale.stepsPerNumber < 3 ? 3 : scale.stepsPerNumber)
      : 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = (_below + scale.clicksPerTurn + 1) * _spacing + 48;
    return SizedBox(
      height: height,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: CustomPaint(
          size: Size(width, height),
          painter: RulerPainter(
            scale: scale,
            spacing: _spacing,
            below: _below,
            highlight: highlight,
            belowLabel: l10n.grinderRulerBelowZero,
            wrapLabel: scale.maxTurns > 1
                ? '↻ ${l10n.grinderRulerWrap}'
                : l10n.grinderRulerStop,
            wrapReading: scale.maxTurns > 1
                ? l10n.grind(scale, scale.clicksPerTurn)
                : null,
          ),
        ),
      ),
    );
  }
}

class RulerPainter extends CustomPainter {
  RulerPainter({
    required this.scale,
    required this.spacing,
    required this.below,
    required this.belowLabel,
    required this.wrapLabel,
    this.wrapReading,
    this.highlight,
  });

  final GrinderScale scale;
  final double spacing;
  final int below;
  final int? highlight;
  final String belowLabel;
  final String wrapLabel;
  final String? wrapReading;

  static const _left = 24.0;
  static const _baseY = 52.0;

  double _x(int click) => _left + (click + below) * spacing;

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    double size = 12,
    FontWeight weight = FontWeight.w600,
    Color color = DialInColors.ink,
    String? family,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          fontFamily: family,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, 0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final faded = DialInColors.ink.withValues(alpha: 0.35);
    final line = Paint()
      ..color = DialInColors.ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final fadedLine = Paint()
      ..color = faded
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final end = scale.clicksPerTurn;

    // Below-zero band.
    if (below > 0) {
      final band = Rect.fromLTRB(_x(-below) - 8, 4, _x(0) - 6, size.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, const Radius.circular(8)),
        Paint()..color = DialInColors.bitter.withValues(alpha: 0.12),
      );
      _text(
        canvas,
        belowLabel,
        Offset(band.center.dx, 6),
        size: 10,
        color: faded,
      );
    }

    // Baseline.
    canvas
      ..drawLine(Offset(_x(-below), _baseY), Offset(_x(0), _baseY), fadedLine)
      ..drawLine(Offset(_x(0), _baseY), Offset(_x(end - 1), _baseY), line);

    // Highlighted click.
    final h = highlight;
    if (h != null && h >= -below && h < end) {
      canvas.drawCircle(
        Offset(_x(h), _baseY),
        11,
        Paint()..color = DialInColors.yellow,
      );
    }

    for (var c = -below; c < end; c++) {
      final r = scale.read(c);
      final isNumber = r.minor == 0;
      final paint = c < 0 ? fadedLine : line;
      final x = _x(c);
      final top = isNumber ? _baseY - 18 : _baseY - 9;
      canvas.drawLine(Offset(x, top), Offset(x, _baseY), paint);
      final color = c < 0 ? faded : DialInColors.ink;
      if (isNumber) {
        _text(
          canvas,
          c < 0 ? '−${r.major}' : '${r.major}',
          Offset(x, _baseY - 40),
          size: 18,
          weight: FontWeight.w800,
          color: color,
          family: DialInFonts.display,
        );
      }
      if (scale.stepsPerNumber > 1) {
        _text(
          canvas,
          isNumber ? '${r.major}.0' : '.${r.minor}',
          Offset(x, _baseY + 6),
          size: isNumber ? 11 : 10,
          weight: isNumber ? FontWeight.w700 : FontWeight.w500,
          color: color,
        );
      }
    }

    // What comes after the last click of the turn.
    final wx = _x(end);
    if (wrapReading != null) {
      final dash = Paint()
        ..color = DialInColors.orange
        ..strokeWidth = 2;
      for (var y = 8.0; y < size.height - 6; y += 7) {
        canvas.drawLine(Offset(wx, y), Offset(wx, y + 3.5), dash);
      }
      canvas.drawLine(
        Offset(_x(end - 1), _baseY),
        Offset(wx, _baseY),
        fadedLine,
      );
      _text(
        canvas,
        wrapReading!,
        Offset(wx, _baseY + 6),
        size: 11,
        weight: FontWeight.w700,
        color: DialInColors.orange,
      );
      _text(
        canvas,
        wrapLabel,
        Offset(wx, _baseY + 22),
        size: 10,
        color: DialInColors.orange,
      );
    } else {
      final stopX = _x(end - 1) + spacing * 0.5;
      canvas.drawLine(
        Offset(stopX, _baseY - 22),
        Offset(stopX, _baseY + 4),
        Paint()
          ..color = DialInColors.error
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      _text(
        canvas,
        wrapLabel,
        Offset(stopX, _baseY + 22),
        size: 10,
        color: DialInColors.error,
      );
    }
  }

  @override
  bool shouldRepaint(RulerPainter old) =>
      old.scale != scale ||
      old.highlight != highlight ||
      old.spacing != spacing ||
      old.wrapLabel != wrapLabel ||
      old.belowLabel != belowLabel;
}
