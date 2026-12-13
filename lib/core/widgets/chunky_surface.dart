import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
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
    this.band,
    this.head,
    this.fadeTo,
    this.swash = 1,
    this.swashBlur = 0,
    this.ring,
    super.key,
  });

  final Color color;
  final Widget? child;

  /// When set, the inked fill fades from [color] on the left to this colour
  /// on the right (Taste & Fix's sour → bitter tile).
  final Color? fadeTo;

  /// The C4 swash's size: 1 as drawn, smaller where it distracts, 0 none.
  final double swash;

  /// Blurs the swash (a sigma in pixels) where it would fight the text.
  final double swashBlur;

  /// A coloured border just inside the ink outline (a picked cell), with a
  /// hairline of ink on its inner edge so it reads on any fill.
  final Color? ring;

  /// A strip of another colour along the bottom with an ink line on top,
  /// like the Home tiles' cream label band: (height, colour).
  final (double, Color)? band;

  /// A strip of another colour along the top with an ink line under it,
  /// like the picked filter recipe's blue header: (height, colour).
  final (double, Color)? head;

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
        band: band,
        head: head,
        fadeTo: fadeTo,
        swash: swash,
        swashBlur: swashBlur,
        ring: ring,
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
    this.band,
    this.head,
    this.fadeTo,
    this.swash = 1,
    this.swashBlur = 0,
    this.ring,
  });

  final Color color;
  final Color? fadeTo;
  final double swash;
  final double swashBlur;

  /// A coloured border just inside the ink outline (a picked cell), with a
  /// hairline of ink on its inner edge so it reads on any fill.
  final Color? ring;
  final Color ink;
  final double outlineWidth;
  final double radius;
  final Offset shadowOffset;
  final double pressed;
  final SurfaceDepth depth;
  final bool dashed;
  final (double, Color)? band;
  final (double, Color)? head;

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

    if (depth == SurfaceDepth.inked) {
      _paintInked(canvas, base, face, r);
      return;
    }

    // Hard shadow: stays put while the face moves onto it.
    canvas.drawRRect(
      RRect.fromRectAndRadius(base.shift(shadowOffset), Radius.circular(r)),
      Paint()..color = ink,
    );

    final rrect = RRect.fromRectAndRadius(face, Radius.circular(r));
    paintSkeuoFill(canvas, rrect, color, depth);
    _paintBand(canvas, Path()..addRRect(rrect), face);
    _paintHead(canvas, Path()..addRRect(rrect), face);

    _stroke(canvas, Path()..addRRect(rrect.deflate(outlineWidth / 2)));
  }

  /// C4: the same shapes, drawn through [inkWobble]. The shadow is the
  /// face's own shape, shifted, as on the logo's tile.
  void _paintInked(Canvas canvas, Rect base, Rect face, double r) {
    final shadow = _inkedShape(base.size, r, inset: 0);
    final shape = _inkedShape(base.size, r, inset: outlineWidth / 2);
    final rrect = RRect.fromRectAndRadius(face, Radius.circular(r));
    canvas
      ..drawPath(shadow.shift(shadowOffset), Paint()..color = ink)
      ..drawPath(shape.shift(face.topLeft), _fill(face));
    _paintHead(canvas, shape.shift(face.topLeft), face);
    canvas
      ..save()
      ..clipRRect(rrect);
    paintInkSwash(canvas, rrect, scale: swash, blur: swashBlur);
    canvas.restore();
    _paintBand(canvas, shape.shift(face.topLeft), face);
    _paintRing(canvas, base.size, face, r);
    _stroke(canvas, shape.shift(face.topLeft));
  }

  static const _ringWidth = 4.0;

  void _paintRing(Canvas canvas, Size size, Rect face, double r) {
    final ring = this.ring;
    if (ring == null) return;
    const w = _ringWidth;
    canvas
      ..drawPath(
        _inkedShape(size, r, inset: outlineWidth + w / 2).shift(face.topLeft),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w + outlineWidth / 2
          ..color = ring,
      )
      ..drawPath(
        _inkedShape(
          size,
          r,
          inset: outlineWidth * 1.25 + w,
        ).shift(face.topLeft),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = ink.withValues(alpha: 0.55),
      );
  }

  Paint _fill(Rect face) {
    final paint = Paint()..color = color;
    final to = fadeTo;
    if (to == null) return paint;
    return paint
      ..shader = LinearGradient(colors: [color, to]).createShader(face);
  }

  void _paintHead(Canvas canvas, Path clip, Rect face) {
    final (height, fill) = head ?? (0.0, color);
    if (height <= 0) return;
    final bottom = face.top + height;
    canvas
      ..save()
      ..clipPath(clip)
      ..drawRect(
        Rect.fromLTRB(face.left, face.top, face.right, bottom),
        Paint()..color = fill,
      )
      ..drawLine(
        Offset(face.left, bottom),
        Offset(face.right, bottom),
        Paint()
          ..color = ink
          ..strokeWidth = outlineWidth * 0.8,
      )
      ..restore();
  }

  void _paintBand(Canvas canvas, Path clip, Rect face) {
    final (height, fill) = band ?? (0.0, color);
    if (height <= 0) return;
    final top = face.bottom - height;
    canvas
      ..save()
      ..clipPath(clip)
      ..drawRect(
        Rect.fromLTRB(face.left, top, face.right, face.bottom),
        Paint()..color = fill,
      )
      ..drawLine(
        Offset(face.left, top),
        Offset(face.right, top),
        Paint()
          ..color = ink
          ..strokeWidth = outlineWidth,
      )
      ..restore();
  }

  /// Wobbly rounded rect at the origin, cached: buttons repaint on every
  /// press frame.
  static Path _inkedShape(
    Size size,
    double r, {
    required double inset,
  }) {
    final key = (size, r, inset);
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(r),
    ).deflate(inset);
    final path = inkWobble(
      Path()..addRRect(rrect),
      amplitude: inkAmplitude(size),
      seed: inkSeed(size),
    );
    if (_cache.length >= 96) _cache.remove(_cache.keys.first);
    return _cache[key] = path;
  }

  static final _cache = <(Size, double, double), Path>{};

  void _stroke(Canvas canvas, Path path) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outlineWidth
      ..strokeJoin = StrokeJoin.round
      ..color = ink;
    if (!dashed) {
      canvas.drawPath(path, outline);
      return;
    }
    outline.strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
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
      old.dashed != dashed ||
      old.band != band ||
      old.head != head ||
      old.fadeTo != fadeTo ||
      old.swash != swash ||
      old.swashBlur != swashBlur ||
      old.ring != ring;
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
  if (depth == SurfaceDepth.flat || depth == SurfaceDepth.inked) {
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
