import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/features/grind/widgets/grinder_dial.dart';
import 'package:flutter/material.dart';

/// The grinder's wheel as a small, flat symbol: a metal disc with one tick
/// per number, the grinder's cap colour and the orange pointer. The ticks
/// turn with the setting, like the big wheel, but there are no numbers or
/// knurls to blur at this size.
class MiniWheel extends StatelessWidget {
  const MiniWheel({required this.grinder, this.size = 36, super.key});

  final Grinder grinder;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = grinder.scale;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: MiniWheelPainter(
          turn: grinder.position / scale.ticksPerTurn,
          numbers: scale.clicksPerTurn ~/ scale.stepsPerNumber,
          cap: grinderColor(grinder),
        ),
      ),
    );
  }
}

class MiniWheelPainter extends CustomPainter {
  const MiniWheelPainter({
    required this.turn,
    required this.numbers,
    required this.cap,
  });

  /// The setting as a fraction of a full turn.
  final double turn;

  /// Ticks around the face, one per number.
  final int numbers;
  final Color cap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 1;
    final c = size.center(Offset.zero);
    final outline = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas
      ..drawCircle(c, r, Paint()..color = DialInColors.metalMid)
      ..drawCircle(c, r * 0.8, Paint()..color = DialInColors.metalLight)
      ..drawCircle(c, r, outline);

    // Same sense as the big wheel: the face turns clockwise to lower
    // numbers under the pointer at the bottom.
    final tick = Paint()
      ..color = DialInColors.ink
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final n = numbers.clamp(1, 16);
    for (var i = 0; i < n; i++) {
      final a = math.pi / 2 + (i / n - turn) * 2 * math.pi;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * r * 0.62, c + d * r * 0.78, tick);
    }

    canvas
      ..drawCircle(c, r * 0.4, Paint()..color = cap)
      ..drawCircle(c, r * 0.4, outline..strokeWidth = 1.6);

    final p = r * 0.26;
    final pointer = Path()
      ..moveTo(c.dx, c.dy + r - p * 1.3)
      ..lineTo(c.dx + p, c.dy + r + 1)
      ..lineTo(c.dx - p, c.dy + r + 1)
      ..close();
    canvas
      ..drawPath(pointer, Paint()..color = DialInColors.orange)
      ..drawPath(pointer, outline..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(MiniWheelPainter old) =>
      old.turn != turn || old.numbers != numbers || old.cap != cap;
}
