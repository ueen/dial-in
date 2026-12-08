import 'dart:async';

import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tabs that are titles, with no container: the options side by side in
/// the display face, the selected one in ink on a slanted yellow marker
/// underline, the others faded. For choices that switch the whole screen
/// below (espresso / filter), where a [PillToggle] would read as just
/// another setting.
class TitleTabs<T> extends StatelessWidget {
  const TitleTabs({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.fontSize = 24,
    super.key,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final double fontSize;

  @override
  Widget build(BuildContext context) => FittedBox(
    // One line: on narrow screens the titles shrink instead of wrapping.
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, o) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 16),
          _TitleTab(
            label: o.label,
            selected: o.value == selected,
            fontSize: fontSize,
            onPressed: () {
              if (o.value == selected) return;
              unawaited(HapticFeedback.selectionClick());
              onChanged(o.value);
            },
          ),
        ],
      ],
    ),
  );
}

class _TitleTab extends StatelessWidget {
  const _TitleTab({
    required this.label,
    required this.selected,
    required this.fontSize,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final double fontSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        // Room below the text for the marker.
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 12),
        child: CustomPaint(
          painter: _MarkerPainter(
            on: selected,
            color: DialInColors.yellow,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 150),
              style: TextStyle(
                fontFamily: DialInFonts.display,
                fontWeight: FontWeight.w800,
                fontSize: fontSize,
                height: 1.15,
                color: selected
                    ? DialInColors.ink
                    : DialInColors.ink.withValues(alpha: 0.35),
              ),
              child: Text(label, maxLines: 1),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A chunky, slightly slanted yellow bar under the title, with an ink
/// outline and a hard shadow, like a comic marker.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter({required this.on, required this.color});

  final bool on;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!on) return;
    final w = size.width;
    final y = size.height + 1;
    final bar = Path()
      ..moveTo(0, y + 1)
      ..lineTo(w, y - 1)
      ..lineTo(w + 1, y + 6)
      ..lineTo(1, y + 8)
      ..close();
    canvas
      ..drawPath(
        bar.shift(const Offset(2, 2)),
        Paint()..color = DialInColors.ink,
      )
      ..drawPath(bar, Paint()..color = color)
      ..drawPath(
        bar,
        Paint()
          ..color = DialInColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.on != on || old.color != color;
}
