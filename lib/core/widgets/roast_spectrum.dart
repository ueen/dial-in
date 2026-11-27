import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:dial_in/core/theme/roast_colors.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The seven glossy beans, extremely light → extremely dark.
class RoastSpectrum extends StatelessWidget {
  const RoastSpectrum({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final RoastLevel selected;
  final ValueChanged<RoastLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = DialInTokens.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        for (final r in RoastLevel.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: r == selected,
              label: l10n.roastName(r),
              child: GestureDetector(
                onTap: () => onChanged(r),
                child: AnimatedScale(
                  scale: r == selected ? 1.25 : 0.9,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  child: AspectRatio(
                    aspectRatio: 0.8,
                    child: CustomPaint(
                      painter: BeanPainter(
                        color: r.color,
                        ink: tokens.ink,
                        depth: SurfaceDepth.flat,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
