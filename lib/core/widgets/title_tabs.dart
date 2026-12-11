import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/ink_line.dart';
import 'package:dial_in/core/widgets/pill_toggle.dart';
import 'package:flutter/material.dart';

/// Tabs that are titles, with no container: the options side by side in
/// the display face, the selected one in ink over a slanted yellow marker
/// stroke (the design canvas's "Brew filter · new design"), the others
/// faded. For choices that switch the
/// whole screen below (espresso / filter), where a [PillToggle] would read
/// as just another setting.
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
        // Room around the text for the marker's ends.
        padding: const EdgeInsets.fromLTRB(4, 6, 8, 8),
        child: CustomPaint(
          painter: _MarkerPainter(on: selected, color: DialInColors.yellow),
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
  );
}

/// A slanted yellow marker stroke behind the lower half of the title,
/// rising to the right, with a light hand wobble and no outline.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter({required this.on, required this.color});

  final bool on;
  final Color color;

  /// The stroke as drawn on the canvas, 104 × 22 under a 30 px title.
  static final _stroke = Path()
    ..moveTo(4, 14)
    ..cubicTo(30, 6, 70, 4, 100, 6)
    ..lineTo(98, 18)
    ..cubicTo(70, 15, 34, 17, 6, 21)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    if (!on || size.isEmpty) return;
    // From just left of the text to past its end, over its lower half.
    final sx = (size.width + 22) / 104;
    final sy = size.height / 34;
    final marker = _stroke.transform(
      (Matrix4.identity()
            ..translateByDouble(-6, size.height * 0.5, 0, 1)
            ..scaleByDouble(sx, sy, 1, 1))
          .storage,
    );
    canvas.drawPath(
      inkWobble(marker, amplitude: 0.8, seed: 5),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.on != on || old.color != color;
}
