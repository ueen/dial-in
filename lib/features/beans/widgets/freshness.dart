import 'dart:math' as math;

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/domain/beans/bean_age.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/features/beans/widgets/bean_photo.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Opens the freshness sheet: the roast's whole range, resting · ideal ·
/// fading, with where these beans are on it.
Future<void> showFreshnessSheet(
  BuildContext context, {
  required RoastLevel roast,
  required BeanAge age,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _FreshnessSheet(roast: roast, age: age),
);

class _FreshnessSheet extends StatelessWidget {
  const _FreshnessSheet({required this.roast, required this.age});

  final RoastLevel roast;
  final BeanAge age;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final w = BeanAge.windowFor(roast);
    Widget band(Freshness f, String span) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Opacity(
        opacity: f == age.freshness ? 1 : 0.55,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              child: Text(
                '${l10n.freshnessName(f)}\n$span',
                style: text.titleSmall,
              ),
            ),
            Expanded(
              child: Text(l10n.freshnessHint(f), style: text.bodyMedium),
            ),
          ],
        ),
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.freshnessTitle, style: text.headlineSmall),
            Text(l10n.roastName(roast), style: text.bodyMedium),
            const SizedBox(height: 16),
            FreshnessRange(roast: roast, age: age),
            const SizedBox(height: 6),
            band(Freshness.resting, l10n.freshnessUntil(w.idealFrom)),
            band(
              Freshness.ideal,
              l10n.freshnessSpan(w.idealFrom, w.idealUntil),
            ),
            band(Freshness.fading, l10n.freshnessAfter(w.idealUntil)),
          ],
        ),
      ),
    );
  }
}

/// The roast's freshness range as one bar (resting · ideal · fading, in
/// days since roasting) and, given an [age], an orange marker where the
/// beans are.
class FreshnessRange extends StatelessWidget {
  const FreshnessRange({required this.roast, this.age, super.key});

  final RoastLevel roast;
  final BeanAge? age;

  // Room for the age above the marker, clear of its tip.
  static const _barTop = 32.0;
  static const _barHeight = 12.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final w = BeanAge.windowFor(roast);
    // Half the ideal window again past its end, so fading shows too.
    final end = w.idealUntil + (w.idealUntil - w.idealFrom) ~/ 2;
    final age = this.age;
    const tick = TextStyle(
      fontFamily: DialInFonts.body,
      fontWeight: FontWeight.w600,
      fontSize: 11,
      height: 1.25,
      color: DialInColors.ink,
    );
    return Semantics(
      label: age == null
          ? null
          : '${l10n.freshnessName(age.freshness)}, ${l10n.beanAge(age.days)}',
      excludeSemantics: true,
      child: SizedBox(
        height: _barTop + _barHeight + 21,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            double x(int days) => width * (days / end).clamp(0.0, 1.0);
            Widget label(int days, String text) => Positioned(
              top: _barTop + _barHeight + 4,
              left: (x(days) - 20).clamp(0.0, width - 40),
              width: 40,
              child: Text(text, style: tick, textAlign: TextAlign.center),
            );
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: _barTop,
                  left: 0,
                  right: 0,
                  height: _barHeight,
                  child: CustomPaint(
                    painter: _BarPainter(
                      from: w.idealFrom / end,
                      until: w.idealUntil / end,
                    ),
                  ),
                ),
                label(0, '0'),
                label(w.idealFrom, '${w.idealFrom}'),
                label(w.idealUntil, '${w.idealUntil}'),
                Positioned(
                  top: _barTop + _barHeight + 4,
                  right: 0,
                  child: Text(l10n.freshnessDays, style: tick),
                ),
                if (age != null) ...[
                  Positioned(
                    top: 0,
                    left: (x(age.days) - 50).clamp(0.0, width - 100),
                    width: 100,
                    child: Text(
                      age.days > end
                          ? '${l10n.beanAgeShort(age.days)} →'
                          : l10n.beanAgeShort(age.days),
                      textAlign: TextAlign.center,
                      style: tick.copyWith(
                        fontFamily: DialInFonts.display,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ),
                  Positioned(
                    top: _barTop - 8,
                    left: x(age.days) - 9,
                    child: const CustomPaint(
                      size: Size(18, _barHeight + 10),
                      painter: _MarkerPainter(),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({required this.from, required this.until});

  /// Where the ideal window opens and closes, as a share of the bar.
  final double from;
  final double until;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final a = size.width * from;
    final b = size.width * until;
    canvas
      ..save()
      ..clipRRect(bar)
      ..drawRect(
        Rect.fromLTRB(0, 0, a, size.height),
        Paint()..color = FreshnessChip.colorOf(Freshness.resting),
      )
      ..drawRect(
        Rect.fromLTRB(a, 0, b, size.height),
        Paint()..color = FreshnessChip.colorOf(Freshness.ideal),
      )
      ..drawRect(
        Rect.fromLTRB(b, 0, size.width, size.height),
        Paint()..color = FreshnessChip.colorOf(Freshness.fading),
      )
      // The white swash, top left.
      ..drawLine(
        Offset(size.height * 0.6, size.height * 0.32),
        Offset(math.min(a, size.width * 0.3), size.height * 0.32),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas
      ..drawLine(Offset(a, 0), Offset(a, size.height), ink)
      ..drawLine(Offset(b, 0), Offset(b, size.height), ink)
      ..drawRRect(bar, ink);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.from != from || old.until != until;
}

/// The dial's orange marker, pointing down into the bar, with a line
/// through it.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = DialInColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final c = size.width / 2;
    final tri = Path()
      ..moveTo(c - 8, 0)
      ..lineTo(c + 8, 0)
      ..lineTo(c, 12)
      ..close();
    canvas
      ..drawLine(Offset(c, 10), Offset(c, size.height), ink)
      ..drawPath(tri, Paint()..color = DialInColors.orange)
      ..drawPath(tri, ink);
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => false;
}
