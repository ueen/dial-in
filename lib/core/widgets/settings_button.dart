import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/round_icon_button.dart';
import 'package:flutter/material.dart';

/// Home's settings button: the design board's gear on a yellow disc
/// (eight spokes, a ring and a centre dot).
class SettingsButton extends StatelessWidget {
  const SettingsButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  static const _size = 46.0;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: Icons.settings_rounded,
    label: label,
    onPressed: onPressed,
    size: _size,
    color: DialInColors.yellow,
    shadowOffset: const Offset(3, 3),
    symbol: const CustomPaint(
      size: Size.square(_size),
      painter: _GearPainter(),
    ),
  );
}

/// The gear on the board's 42-unit disc, centred.
class _GearPainter extends CustomPainter {
  const _GearPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / 42;
    final c = size.center(Offset.zero);
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4 * k;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * 9 * k, c + d * 13 * k, ink);
    }
    canvas
      ..drawCircle(c, 8.5 * k, Paint()..color = DialInColors.yellow)
      ..drawCircle(c, 8.5 * k, ink..strokeWidth = 3 * k)
      ..drawCircle(c, 2.6 * k, Paint()..color = DialInColors.ink);
  }

  @override
  bool shouldRepaint(_GearPainter old) => false;
}
