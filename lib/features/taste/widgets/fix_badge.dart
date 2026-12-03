import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Espresso yield change in tenths of a gram: 2–4 g, or 4–6 g when big.
(int, int) yieldStepDg(FixSize? size) =>
    size == FixSize.big ? (40, 60) : (20, 40);

/// Filter ratio change in tenths: 0.5, or 1 when big.
int ratioStepX10(FixSize? size) => size == FixSize.big ? 10 : 5;

/// The cheat sheet's arrows as a small tilted pill: grind arrows that
/// squeeze (finer) or spread (coarser), in the ruler's orange; yield and
/// ratio arrows up or down, with the amount. Decorative: the cell or card
/// it sits on says the same in words.
class FixBadge extends StatelessWidget {
  const FixBadge({required this.fix, this.scale = 1, super.key});

  final TasteFix fix;
  final double scale;

  /// Whether [fix] has a badge (channeling and the sweet spot have none).
  static bool hasBadge(TasteFix fix) => _glyph(fix.action) != null;

  static (IconData, Color)? _glyph(FixAction a) => switch (a) {
    FixAction.grindFiner => (Icons.compress_rounded, DialInColors.orange),
    FixAction.grindCoarser => (Icons.expand_rounded, DialInColors.orange),
    FixAction.longerYield ||
    FixAction.moreWater => (Icons.arrow_upward_rounded, DialInColors.caramel),
    FixAction.shorterYield ||
    FixAction.lessWater => (Icons.arrow_downward_rounded, DialInColors.caramel),
    FixAction.sweetSpot || FixAction.puckPrep || FixAction.evenBed => null,
  };

  String _label(AppLocalizations l10n) {
    final (lo, hi) = yieldStepDg(fix.size);
    final grams = l10n.brewGrams('${l10n.tenths(lo)}–${l10n.tenths(hi)}');
    final ratio = l10n.tenths(ratioStepX10(fix.size));
    return switch (fix.action) {
      FixAction.grindFiner => l10n.fixShortFiner,
      FixAction.grindCoarser => l10n.fixShortCoarser,
      FixAction.longerYield => '+$grams',
      FixAction.shorterYield => '−$grams',
      FixAction.moreWater => l10n.fixShortRatio('+$ratio'),
      FixAction.lessWater => l10n.fixShortRatio('−$ratio'),
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final glyph = _glyph(fix.action);
    if (glyph == null) return const SizedBox.shrink();
    final (icon, color) = glyph;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.05,
        child: ChunkySurface(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          radius: double.infinity,
          shadowOffset: Offset(1.5 * scale, 1.5 * scale),
          padding: EdgeInsets.fromLTRB(
            4 * scale,
            2 * scale,
            7 * scale,
            2 * scale,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16 * scale, color: color, weight: 700),
              SizedBox(width: 2 * scale),
              Text(
                _label(context.l10n),
                maxLines: 1,
                style: TextStyle(
                  fontFamily: DialInFonts.display,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5 * scale,
                  height: 1.1,
                  color: DialInColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
