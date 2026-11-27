import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:flutter/material.dart';

enum ChunkyButtonSize { medium, large }

/// The big, toy-like button. Use [ChunkyButton.next] for the "Next →"
/// hand-off at the end of each workflow.
class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    required this.label,
    required this.onPressed,
    this.color = DialInColors.yellow,
    this.leading,
    this.trailing,
    this.size = ChunkyButtonSize.medium,
    this.expand = false,
    super.key,
  });

  /// "Next → {label}" in accent orange, full width.
  const ChunkyButton.next({
    required this.label,
    required this.onPressed,
    super.key,
  }) : color = DialInColors.orange,
       leading = null,
       trailing = const _Arrow(),
       size = ChunkyButtonSize.large,
       expand = true;

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Widget? leading;
  final Widget? trailing;
  final ChunkyButtonSize size;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final large = size == ChunkyButtonSize.large;
    final style = TextStyle(
      fontFamily: DialInFonts.display,
      fontWeight: FontWeight.w800,
      fontSize: large ? 22 : 17,
      color: DialInColors.ink,
      height: 1.1,
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        // Long labels ("Weiter: Schmecken & Fixen") shrink instead of
        // being cut off.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: style, maxLines: 1),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: large ? 68 : 52),
        child: ChunkySurface(
          color: color,
          pressed: pressed,
          padding: EdgeInsets.symmetric(
            horizontal: large ? 24 : 18,
            vertical: large ? 18 : 12,
          ),
          child: ExcludeSemantics(
            child: Center(widthFactor: 1, child: content),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 30,
    height: 22,
    child: CustomPaint(painter: _ArrowPainter()),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = DialInColors.ink
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final mid = size.height / 2;
    canvas
      ..drawLine(Offset(2, mid), Offset(size.width - 3, mid), p)
      ..drawPath(
        Path()
          ..moveTo(size.width - 11, 3)
          ..lineTo(size.width - 3, mid)
          ..lineTo(size.width - 11, size.height - 3),
        p,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => false;
}
