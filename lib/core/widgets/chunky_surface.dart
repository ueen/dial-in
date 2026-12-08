import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:flutter/material.dart';

/// The base look of every chunky control: a filled rounded shape with an ink
/// outline and a hard (blur-free) offset shadow, plus the skeuomorphic layer
/// selected by [SurfaceDepth].
///
/// [pressed] (0–1) pushes the face towards its shadow, so the shadow shrinks.
class ChunkySurface extends StatelessWidget {
  const ChunkySurface({
    required this.color,
    this.child,
    this.radius,
    this.pressed = 0,
    this.shadowOffset,
    this.padding = EdgeInsets.zero,
    this.depth,
    this.dashed = false,
    super.key,
  });

  final Color color;
  final Widget? child;

  /// A dashed outline, like the cheat sheet's "sour and bitter" sticker.
  final bool dashed;

  /// Corner radius. `double.infinity` gives a stadium (pill). Defaults to the
  /// theme's token radius.
  final double? radius;

  final double pressed;
  final Offset? shadowOffset;
  final EdgeInsetsGeometry padding;

  /// Overrides the theme's [DialInTokens.depth].
  final SurfaceDepth? depth;

  /// How far (as a share of the shadow) the face travels when fully pressed.
  static const pressTravel = 0.75;

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    final offset = shadowOffset ?? tokens.shadowOffset;
    return CustomPaint(
      painter: ChunkySurfacePainter(
        color: color,
        ink: tokens.ink,
        outlineWidth: tokens.outlineWidth,
        radius: radius ?? tokens.radius,
        shadowOffset: offset,
        pressed: pressed,
        depth: depth ?? tokens.depth,
        dashed: dashed,
      ),
      child: Padding(
        padding: EdgeInsets.only(right: offset.dx, bottom: offset.dy),
        child: Transform.translate(
          offset: offset * pressed * pressTravel,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class ChunkySurfacePainter extends CustomPainter {
  const ChunkySurfacePainter({
    required this.color,
    required this.ink,
    required this.outlineWidth,
    required this.radius,
    required this.shadowOffset,
    required this.pressed,
    required this.depth,
    this.dashed = false,
  });

  final Color color;
  final Color ink;
  final double outlineWidth;
  final double radius;
  final Offset shadowOffset;
  final double pressed;
  final SurfaceDepth depth;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final faceSize = Size(
      size.width - shadowOffset.dx,
      size.height - shadowOffset.dy,
    );
    if (faceSize.isEmpty) return;
    final r = math.min(radius, faceSize.shortestSide / 2);
    final base = Offset.zero & faceSize;
    final face = base.shift(
      shadowOffset * pressed * ChunkySurface.pressTravel,
    );

    // Hard shadow: stays put while the face moves onto it.
    canvas.drawRRect(
      RRect.fromRectAndRadius(base.shift(shadowOffset), Radius.circular(r)),
      Paint()..color = ink,
    );

    final rrect = RRect.fromRectAndRadius(face, Radius.circular(r));
    paintSkeuoFill(canvas, rrect, color, depth);

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outlineWidth
      ..color = ink;
    if (!dashed) {
      canvas.drawRRect(rrect.deflate(outlineWidth / 2), outline);
      return;
    }
    outline.strokeCap = StrokeCap.round;
    final path = Path()..addRRect(rrect.deflate(outlineWidth / 2));
    for (final metric in path.computeMetrics()) {
      // Spread the dashes evenly, so the seam does not show.
      final count = math.max((metric.length / _dashPeriod).round(), 1);
      final period = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(
          metric.extractPath(i * period, i * period + period * _dashShare),
          outline,
        );
      }
    }
  }

  static const _dashPeriod = 9.0;
  static const _dashShare = 0.5;

  @override
  bool shouldRepaint(ChunkySurfacePainter old) =>
      old.color != color ||
      old.ink != ink ||
      old.outlineWidth != outlineWidth ||
      old.radius != radius ||
      old.shadowOffset != shadowOffset ||
      old.pressed != pressed ||
      old.depth != depth ||
      old.dashed != dashed;
}

Color _tint(Color c, double amount) => Color.lerp(c, Colors.white, amount)!;
Color _shade(Color c, double amount) => Color.lerp(c, Colors.black, amount)!;

/// Fills [rrect] with [color] and the skeuomorphic layer for [depth].
///
/// Shared by every surface (cards, buttons, pills, beans) so the look stays
/// consistent.
void paintSkeuoFill(
  Canvas canvas,
  RRect rrect,
  Color color,
  SurfaceDepth depth,
) {
  final rect = rrect.outerRect;
  if (depth == SurfaceDepth.flat) {
    canvas.drawRRect(rrect, Paint()..color = color);
    return;
  }
  if (depth == SurfaceDepth.satin) {
    _paintSatin(canvas, rrect, color);
    return;
  }

  // Soft body shading, light from above.
  canvas
    ..drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_tint(color, 0.28), color, _shade(color, 0.12)],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    )
    ..save()
    ..clipRRect(rrect);

  if (depth == SurfaceDepth.rich) {
    _paintHalftone(canvas, rect, _shade(color, 0.35));
  }

  // Crisp comic highlight band across the top.
  final inset = math.max(rrect.tlRadiusX * 0.55, 6);
  final band = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      rect.left + inset,
      rect.top + 4,
      rect.right - inset,
      rect.top + math.max(rect.height * 0.42, 8),
    ),
    Radius.circular(math.max(rrect.tlRadiusX - 4, 4)),
  );
  canvas.drawRRect(
    band,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.62),
          Colors.white.withValues(alpha: 0.08),
        ],
      ).createShader(band.outerRect),
  );

  // Little specular "glint", the comic shorthand for shiny.
  final glintH = math.min(rect.height * 0.14, 7).toDouble();
  if (rect.width > 40 && glintH >= 3) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left + inset + 4,
          rect.top + 7,
          math.min(rect.width * 0.12, 22),
          glintH,
        ),
        Radius.circular(glintH / 2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  if (depth == SurfaceDepth.rich) {
    // Bevel: bright rim along the top, dark lip along the bottom.
    final bevel = rrect.deflate(3.5);
    canvas.drawRRect(
      bevel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.75),
            Colors.white.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.22),
          ],
          stops: const [0, 0.4, 0.6, 1],
        ).createShader(bevel.outerRect),
    );
  }
  canvas.restore();
}

/// Flat colour, a soft sheen fading out over the top third and a small glint.
void _paintSatin(Canvas canvas, RRect rrect, Color color) {
  final rect = rrect.outerRect;
  canvas
    ..drawRRect(rrect, Paint()..color = color)
    ..save()
    ..clipRRect(rrect);
  final inset = math.max(rrect.tlRadiusX * 0.55, 6).toDouble();
  final band = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      rect.left + inset,
      rect.top + 4,
      rect.right - inset,
      rect.top + math.max(rect.height * 0.38, 8),
    ),
    Radius.circular(math.max(rrect.tlRadiusX - 4, 4)),
  );
  canvas.drawRRect(
    band,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.34),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(band.outerRect),
  );
  final glintH = math.min(rect.height * 0.11, 5).toDouble();
  if (rect.width > 40 && glintH >= 3) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left + inset + 3,
          rect.top + 7,
          math.min(rect.width * 0.08, 14),
          glintH,
        ),
        Radius.circular(glintH / 2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
  }
  canvas.restore();
}

/// Comic halftone dots that grow towards the bottom edge.
void _paintHalftone(Canvas canvas, Rect rect, Color color) {
  const step = 6.0;
  final top = rect.top + rect.height * 0.55;
  final paint = Paint()..color = color.withValues(alpha: 0.28);
  var row = 0;
  for (var y = top; y < rect.bottom + step; y += step, row++) {
    final t = ((y - top) / (rect.bottom - top)).clamp(0.0, 1.0);
    final r = 0.4 + 1.5 * t;
    final shift = row.isOdd ? step / 2 : 0.0;
    for (var x = rect.left + shift; x < rect.right + step; x += step) {
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }
}
