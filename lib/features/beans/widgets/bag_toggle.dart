import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The bag toggle: a see-through bag full of beans, or an empty one with
/// a line at its bottom. It shows the bag as it is; tapping flips it.
class BagToggle extends StatelessWidget {
  const BagToggle({
    required this.empty,
    required this.onPressed,
    this.size = 40,
    this.color,
    super.key,
  });

  final bool empty;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = empty ? l10n.beanNotEmpty : l10n.beanEmpty;
    return Tooltip(
      message: label,
      child: Pressable(
        semanticLabel: label,
        selected: empty,
        onPressed: onPressed,
        builder: (context, pressed) => SizedBox.square(
          dimension: size,
          child: ChunkySurface(
            color:
                color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
            radius: double.infinity,
            shadowOffset: const Offset(2, 2),
            pressed: pressed,
            child: Center(
              child: BagIcon(empty: empty, size: size * 0.6),
            ),
          ),
        ),
      ),
    );
  }
}

/// A coffee bag, full of solid oval beans or empty.
class BagIcon extends StatelessWidget {
  const BagIcon({required this.empty, this.size = 24, super.key});

  final bool empty;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _BagPainter(empty: empty, ink: DialInColors.ink),
    ),
  );
}

class _BagPainter extends CustomPainter {
  const _BagPainter({required this.empty, required this.ink});

  final bool empty;
  final Color ink;

  // The beans, as (centre x, centre y, turn) on the 24-unit grid.
  static const _beans = [
    (8.6, 18.4, 0.4), (12.2, 18.8, -0.2), (15.8, 18.3, 0.5), //
    (10.3, 15.3, -0.5), (14.0, 15.4, 0.3), (8.4, 12.4, 0.2),
    (12.1, 12.1, -0.3), (15.7, 12.5, 0.6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(k);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    // The body widens a little to its foot; the folded top is a band.
    final body = Path()
      ..moveTo(6, 8)
      ..lineTo(18, 8)
      ..lineTo(19.4, 20.2)
      ..quadraticBezierTo(19.6, 21.6, 18.2, 21.6)
      ..lineTo(5.8, 21.6)
      ..quadraticBezierTo(4.4, 21.6, 4.6, 20.2)
      ..close();
    final top = RRect.fromLTRBR(5.6, 3.2, 18.4, 8, const Radius.circular(1));
    if (empty) {
      // Nothing left but the line on the floor.
      canvas.drawLine(const Offset(8, 18.6), const Offset(16, 18.6), line);
    } else {
      final bean = Paint()..color = ink;
      for (final (x, y, turn) in _beans) {
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(turn)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 3.4, height: 2.4),
            bean,
          )
          ..restore();
      }
    }
    canvas
      ..drawPath(body, line)
      ..drawRRect(top, line)
      ..restore();
  }

  @override
  bool shouldRepaint(_BagPainter old) => old.empty != empty || old.ink != ink;
}
