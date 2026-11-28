import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The dial's numbers laid out straight (CLAUDE.md §12.2): from the first
/// to the last big number, a small `.1 .2` mark for each click in between,
/// and an arrow pointing the way that grinds finer.
class GrinderRuler extends StatelessWidget {
  const GrinderRuler({required this.scale, super.key});

  final GrinderScale scale;

  static const height = 96.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.grinderRulerSemantics(
        scale.firstNumber,
        scale.lastNumber,
        scale.stepsPerNumber,
        scale.higherIsFiner ? l10n.grinderFinerHigher : l10n.grinderFinerLower,
      ),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: RulerPainter(scale: scale, finerLabel: l10n.grindFiner),
        ),
      ),
    );
  }
}

class RulerPainter extends CustomPainter {
  RulerPainter({required this.scale, required this.finerLabel});

  final GrinderScale scale;
  final String finerLabel;

  /// Room for a big number on either end.
  static const _margin = 16.0;

  static const _baseY = 46.0;
  static const _arrowY = 86.0;

  /// Room a sub-step label, a sub-step tick and a big number need. With
  /// less, they are left out (or only every n-th number is labelled).
  static const _minLabelSpacing = 18.0;
  static const _minTickSpacing = 3.0;
  static const _minNumberSpacing = 24.0;

  int get _clicks =>
      (scale.lastNumber - scale.firstNumber) * scale.stepsPerNumber;

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    double size = 11,
    FontWeight weight = FontWeight.w600,
    String? family,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: DialInColors.ink,
          fontFamily: family,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, 0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = _margin;
    final right = size.width - _margin;
    final spacing = (right - left) / _clicks;
    final line = Paint()
      ..color = DialInColors.ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final steps = scale.stepsPerNumber;
    final subTicks = spacing >= _minTickSpacing;
    final subLabels = steps > 1 && spacing >= _minLabelSpacing;
    // Label every n-th number (1, 2, 5, 10, …) when they would collide.
    final need = _minNumberSpacing / (spacing * steps);
    final every = const [1, 2, 5, 10, 20, 50].firstWhere(
      (n) => n >= need,
      orElse: () => 100,
    );
    final lastIndex = _clicks ~/ steps;

    canvas.drawLine(const Offset(left, _baseY), Offset(right, _baseY), line);
    for (var c = 0; c <= _clicks; c++) {
      final x = left + c * spacing;
      final minor = c % steps;
      final isNumber = minor == 0;
      if (!isNumber && !subTicks) continue;
      canvas.drawLine(
        Offset(x, isNumber ? _baseY - 16 : _baseY - 8),
        Offset(x, _baseY),
        line,
      );
      final number = c ~/ steps;
      final labelled =
          number == lastIndex ||
          (number % every == 0 && lastIndex - number >= every);
      if (isNumber && labelled) {
        _text(
          canvas,
          '${scale.firstNumber + number}',
          Offset(x, 4),
          size: 18,
          weight: FontWeight.w800,
          family: DialInFonts.display,
        );
      } else if (subLabels) {
        _text(canvas, '.$minor', Offset(x, _baseY + 5), size: 10);
      }
    }

    // Finer arrow, under the ruler, pointing the way that grinds finer.
    final arrow = Paint()
      ..color = DialInColors.orange
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final tip = scale.higherIsFiner ? right : left;
    final tail = scale.higherIsFiner ? left : right;
    final dir = scale.higherIsFiner ? -1.0 : 1.0;
    canvas
      ..drawLine(Offset(tail, _arrowY), Offset(tip, _arrowY), arrow)
      ..drawPath(
        Path()
          ..moveTo(tip + dir * 9, _arrowY - 7)
          ..lineTo(tip, _arrowY)
          ..lineTo(tip + dir * 9, _arrowY + 7),
        arrow,
      );
    final label = TextPainter(
      text: TextSpan(
        text: finerLabel,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: DialInColors.orange,
          fontFamily: DialInFonts.display,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final mid = (left + right) / 2;
    label.paint(
      canvas,
      Offset(mid - label.width / 2, _arrowY - 8 - label.height),
    );
  }

  @override
  bool shouldRepaint(RulerPainter old) =>
      old.scale != scale || old.finerLabel != finerLabel;
}
