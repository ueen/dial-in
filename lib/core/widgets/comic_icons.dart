import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:flutter/material.dart';

/// Emoji-free, hand-drawn-looking icons in the comic style: chunky filled
/// shapes with ink outlines. Symbols and beans are always drawn flat (owner
/// decision, CLAUDE.md §13); only buttons, cards and the dial follow the
/// selected surface depth.
enum ComicIconKind { bean, dial, cup, tasteGrid }

class ComicIcon extends StatelessWidget {
  const ComicIcon(
    this.kind, {
    this.size = 56,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final ComicIconKind kind;
  final double size;

  /// Main fill colour; each icon has a sensible default.
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    const depth = SurfaceDepth.flat;
    final painter = switch (kind) {
      ComicIconKind.bean => BeanPainter(
        color: color ?? DialInColors.roast,
        ink: tokens.ink,
        depth: depth,
      ),
      ComicIconKind.dial => _DialIconPainter(
        color: color ?? DialInColors.yellow,
        ink: tokens.ink,
        depth: depth,
      ),
      ComicIconKind.cup => _CupPainter(
        color: color ?? DialInColors.cream,
        ink: tokens.ink,
        depth: depth,
      ),
      ComicIconKind.tasteGrid => _TasteGridPainter(
        ink: tokens.ink,
        depth: depth,
      ),
    };
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: CustomPaint(size: Size.square(size), painter: painter),
    );
  }
}

Paint _outline(Color ink, Size size) => Paint()
  ..color = ink
  ..style = PaintingStyle.stroke
  ..strokeWidth = math.max(2, size.shortestSide * 0.045)
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

Offset _shadowOf(Size size) {
  final d = math.max(2, size.shortestSide * 0.05).toDouble();
  return Offset(d, d);
}

Shader _gloss(Rect r, Color c, SurfaceDepth depth) => switch (depth) {
  SurfaceDepth.flat => LinearGradient(colors: [c, c]).createShader(r),
  SurfaceDepth.satin => RadialGradient(
    center: const Alignment(-0.4, -0.5),
    radius: 1.1,
    colors: [Color.lerp(c, Colors.white, 0.22)!, c, c],
    stops: const [0, 0.45, 1],
  ).createShader(r),
  _ => RadialGradient(
    center: const Alignment(-0.4, -0.5),
    radius: 1.05,
    colors: [
      Color.lerp(c, Colors.white, 0.45)!,
      c,
      Color.lerp(c, Colors.black, 0.3)!,
    ],
    stops: const [0, 0.5, 1],
  ).createShader(r),
};

void _glint(Canvas canvas, Offset at, double w, double h, SurfaceDepth depth) {
  if (depth == SurfaceDepth.flat) return;
  final satin = depth == SurfaceDepth.satin;
  canvas.drawOval(
    Rect.fromCenter(
      center: at,
      width: satin ? w * 0.75 : w,
      height: satin ? h * 0.75 : h,
    ),
    Paint()..color = Colors.white.withValues(alpha: satin ? 0.6 : 0.8),
  );
}

/// A glossy coffee bean with its centre crease. Also used for the roast
/// spectrum, so [color] is the roast colour.
class BeanPainter extends CustomPainter {
  const BeanPainter({
    required this.color,
    required this.ink,
    required this.depth,
  });

  final Color color;
  final Color ink;
  final SurfaceDepth depth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = _shadowOf(size);
    final w = size.width - s.dx;
    final h = size.height - s.dy;
    final c = Offset(w / 2, h / 2);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(-0.5);
    final body = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.66,
      height: h * 0.9,
    );
    final rotatedShadow = Offset(
      s.dx * math.cos(0.5) - s.dy * math.sin(0.5),
      s.dx * math.sin(0.5) + s.dy * math.cos(0.5),
    );
    canvas
      ..drawOval(body.shift(rotatedShadow), Paint()..color = ink)
      ..drawOval(body, Paint()..shader = _gloss(body, color, depth));
    final crease = Path()
      ..moveTo(0, -body.height * 0.40)
      ..cubicTo(
        body.width * 0.22,
        -body.height * 0.12,
        -body.width * 0.22,
        body.height * 0.12,
        0,
        body.height * 0.40,
      );
    canvas
      ..drawPath(crease, _outline(ink, size))
      ..drawOval(body, _outline(ink, size));
    _glint(
      canvas,
      Offset(-body.width * 0.2, -body.height * 0.22),
      body.width * 0.18,
      body.height * 0.2,
      depth,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BeanPainter old) =>
      old.color != color || old.ink != ink || old.depth != depth;
}

class _DialIconPainter extends CustomPainter {
  const _DialIconPainter({
    required this.color,
    required this.ink,
    required this.depth,
  });

  final Color color;
  final Color ink;
  final SurfaceDepth depth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = _shadowOf(size);
    final r = (size.shortestSide - s.dx) / 2 - 1;
    final c = Offset(r + 1, r + 1);
    final outline = _outline(ink, size);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawCircle(c + s, r, Paint()..color = ink)
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = const SweepGradient(
            colors: [
              DialInColors.metalLight,
              DialInColors.metalDark,
              DialInColors.metalLight,
              DialInColors.metalMid,
              DialInColors.metalLight,
            ],
          ).createShader(rect),
      );
    // Knurl.
    final knurl = Paint()
      ..color = ink
      ..strokeWidth = outline.strokeWidth * 0.6;
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi / 12;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * r * 0.78, c + d * r * 0.95, knurl);
    }
    canvas.drawCircle(c, r, outline);
    final capR = r * 0.45;
    final cap = Rect.fromCircle(center: c, radius: capR);
    canvas
      ..drawCircle(c, capR, Paint()..shader = _gloss(cap, color, depth))
      ..drawCircle(c, capR, outline);
    _glint(
      canvas,
      c + Offset(-capR * 0.3, -capR * 0.4),
      capR * 0.7,
      capR * 0.35,
      depth,
    );
    // Pointer, at the bottom like on most grinders.
    final p = Path()
      ..moveTo(c.dx, c.dy + r * 0.62)
      ..lineTo(c.dx - r * 0.18, c.dy + r * 1.02)
      ..lineTo(c.dx + r * 0.18, c.dy + r * 1.02)
      ..close();
    canvas
      ..drawPath(p, Paint()..color = DialInColors.orange)
      ..drawPath(p, outline);
  }

  @override
  bool shouldRepaint(_DialIconPainter old) =>
      old.color != color || old.ink != ink || old.depth != depth;
}

class _CupPainter extends CustomPainter {
  const _CupPainter({
    required this.color,
    required this.ink,
    required this.depth,
  });

  final Color color;
  final Color ink;
  final SurfaceDepth depth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = _shadowOf(size);
    final w = size.width - s.dx;
    final h = size.height - s.dy;
    final outline = _outline(ink, size);
    // Handle.
    final handle = Rect.fromLTWH(w * 0.62, h * 0.36, w * 0.3, h * 0.3);
    canvas.drawOval(
      handle,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = outline.strokeWidth * 2.6,
    );
    final body = Path()
      ..moveTo(w * 0.1, h * 0.3)
      ..lineTo(w * 0.74, h * 0.3)
      ..quadraticBezierTo(w * 0.74, h * 0.86, w * 0.42, h * 0.86)
      ..quadraticBezierTo(w * 0.1, h * 0.86, w * 0.1, h * 0.3)
      ..close();
    final bodyRect = Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.64, h * 0.56);
    canvas
      ..drawPath(body.shift(s), Paint()..color = ink)
      ..drawPath(
        body,
        Paint()
          ..shader = depth == SurfaceDepth.flat || depth == SurfaceDepth.satin
              ? LinearGradient(colors: [color, color]).createShader(bodyRect)
              : LinearGradient(
                  colors: [
                    Colors.white,
                    color,
                    Color.lerp(color, DialInColors.latte, 0.6)!,
                  ],
                  stops: const [0, 0.45, 1],
                ).createShader(bodyRect),
      );
    // Crema.
    final crema = Rect.fromLTWH(w * 0.1, h * 0.24, w * 0.64, h * 0.13);
    canvas
      ..drawOval(crema, Paint()..color = DialInColors.caramel)
      ..drawOval(
        crema.deflate(crema.height * 0.22),
        Paint()..color = DialInColors.latte,
      )
      ..drawOval(crema, outline)
      ..drawPath(body, outline);
    // Steam squiggles.
    final steam = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = outline.strokeWidth * 0.8
      ..strokeCap = StrokeCap.round;
    for (final x in [0.3, 0.52]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * x, h * 0.18)
          ..cubicTo(
            w * (x - 0.06),
            h * 0.12,
            w * (x + 0.06),
            h * 0.08,
            w * x,
            h * 0.02,
          ),
        steam,
      );
    }
    _glint(canvas, Offset(w * 0.22, h * 0.5), w * 0.07, h * 0.18, depth);
  }

  @override
  bool shouldRepaint(_CupPainter old) =>
      old.color != color || old.ink != ink || old.depth != depth;
}

class _TasteGridPainter extends CustomPainter {
  const _TasteGridPainter({required this.ink, required this.depth});

  final Color ink;
  final SurfaceDepth depth;

  static const List<Color> _cells = [
    DialInColors.yellow, DialInColors.latte, DialInColors.bitter, //
    DialInColors.lime, DialInColors.orange, DialInColors.bitter,
    DialInColors.lime, DialInColors.latte, DialInColors.roast,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = _shadowOf(size);
    final side = size.shortestSide - s.dx;
    final gap = side * 0.06;
    final cell = (side - 2 * gap) / 3;
    final outline = _outline(ink, size)..strokeWidth *= 0.8;
    for (var i = 0; i < 9; i++) {
      final r = Rect.fromLTWH(
        (i % 3) * (cell + gap),
        (i ~/ 3) * (cell + gap),
        cell,
        cell,
      );
      final rr = RRect.fromRectAndRadius(r, Radius.circular(cell * 0.25));
      canvas
        ..drawRRect(rr.shift(s * 0.6), Paint()..color = ink)
        ..drawRRect(rr, Paint()..shader = _gloss(r, _cells[i], depth))
        ..drawRRect(rr, outline);
    }
    // Check mark on the sweet spot.
    final m = Rect.fromLTWH(cell + gap, cell + gap, cell, cell);
    canvas.drawPath(
      Path()
        ..moveTo(m.left + m.width * 0.24, m.center.dy)
        ..lineTo(m.left + m.width * 0.44, m.bottom - m.height * 0.26)
        ..lineTo(m.right - m.width * 0.2, m.top + m.height * 0.26),
      _outline(ink, size)..strokeWidth *= 1.1,
    );
  }

  @override
  bool shouldRepaint(_TasteGridPainter old) =>
      old.ink != ink || old.depth != depth;
}
