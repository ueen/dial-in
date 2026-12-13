import 'dart:math' as math;
import 'dart:ui';

/// The hand-inked look (docs/adr/0014): every outline and hard shadow is
/// drawn along a slightly wobbly copy of its shape, like a brush pen line.
///
/// The wobble is a sum of sine waves with a whole number of cycles around
/// each closed contour, so it has no seam, and it depends only on the path
/// and [seed], so a surface looks the same on every frame.
///
/// [grain] scales the wavelengths: below 1 the line breathes faster (the
/// logo, drawn on a small grid), above 1 slower.
Path inkWobble(
  Path source, {
  double amplitude = 0.9,
  int seed = 0,
  double grain = 1,
}) {
  final out = Path();
  for (final metric in source.computeMetrics()) {
    final length = metric.length;
    if (length < 1) continue;
    final count = math.max((length / _step).ceil(), 8);
    final step = length / count;
    final waves = _waves(length, seed + metric.contourIndex, grain);
    final points = <Offset>[];
    for (var i = 0; i < count; i++) {
      final s = i * step;
      final t = metric.getTangentForOffset(s);
      if (t == null) continue;
      var d = 0.0;
      for (final w in waves) {
        d += w.amp * math.sin(w.k * s + w.phase);
      }
      final normal = Offset(-t.vector.dy, t.vector.dx);
      points.add(t.position + normal * (d * amplitude));
    }
    if (points.length < 3) continue;
    if (!metric.isClosed) {
      out.moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        out.lineTo(p.dx, p.dy);
      }
      continue;
    }
    // Quadratic curves through the midpoints keep the line smooth.
    Offset mid(int i) =>
        (points[i % points.length] + points[(i + 1) % points.length]) / 2;
    final start = mid(0);
    out.moveTo(start.dx, start.dy);
    for (var i = 1; i <= points.length; i++) {
      final p = points[i % points.length];
      final m = mid(i);
      out.quadraticBezierTo(p.dx, p.dy, m.dx, m.dy);
    }
    out.close();
  }
  return out;
}

/// The wobble for a shape of [size]: under half a pixel on cards, less
/// on small controls. Calm, like the launcher icon: the line breathes, it
/// doesn't squiggle.
double inkAmplitude(Size size) =>
    (size.shortestSide / 48).clamp(0.35, 1).toDouble() * 0.45;

/// A stable seed per shape size, so neighbouring cards of different sizes
/// wobble differently.
int inkSeed(Size size) => (size.width * 7 + size.height * 13).round();

/// The white brush stroke in a surface's top-left corner, the C4 stand-in
/// for gloss: on a home tile a long swoosh down the corner (the design
/// canvas's `M16,44 C19,26 28,17 48,14`), shorter on smaller shapes.
/// Skipped on small shapes (round buttons, chips), so it stays sparse;
/// [scale] shrinks it where it would distract (the taste grid), and [blur]
/// softens it where it would fight crisp text (a dark cell).
void paintInkSwash(
  Canvas canvas,
  RRect rrect, {
  double opacity = 0.8,
  double scale = 1,
  double blur = 0,
}) {
  final rect = rrect.outerRect;
  if (scale <= 0 || rect.shortestSide < 48 || rect.width < 56) return;
  final r = math.min(rrect.tlRadiusX, rect.shortestSide / 2);
  final width = (rect.shortestSide * 0.05).clamp(2.5, 5) * math.sqrt(scale);
  // Inside the outline and clear of a round corner.
  final inset = 6 + width / 2 + math.min(r, 24) * 0.3;
  final reach = math.min(32, rect.shortestSide * 0.3) * scale;
  final o = rect.topLeft + Offset(inset, inset);
  canvas.drawPath(
    Path()
      ..moveTo(o.dx, o.dy + reach)
      ..cubicTo(
        o.dx + reach * 0.1,
        o.dy + reach * 0.4,
        o.dx + reach * 0.38,
        o.dy + reach * 0.1,
        o.dx + reach,
        o.dy,
      ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null,
  );
}

const _step = 3.0;

typedef _Wave = ({double k, double amp, double phase});

List<_Wave> _waves(double length, int seed, double grain) {
  final rnd = math.Random(seed);
  _Wave wave(double wavelength, double amp) {
    final cycles = math.max((length / (wavelength * grain)).round(), 1);
    return (
      k: 2 * math.pi * cycles / length,
      amp: amp,
      phase: rnd.nextDouble() * 2 * math.pi,
    );
  }

  // Two long, slow waves, as calm as the C4 logo: the line breathes, it
  // never jitters.
  return [wave(110, 0.7), wave(46, 0.28)];
}
