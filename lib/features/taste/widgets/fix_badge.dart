import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Espresso yield change in tenths of a gram: 2–4 g, or 4–6 g when big.
(int, int) yieldStepDg(FixSize? size) =>
    size == FixSize.big ? (40, 60) : (20, 40);

/// Filter ratio change in tenths: 0.5, or 1 when big.
int ratioStepX10(FixSize? size) => size == FixSize.big ? 10 : 5;

/// The amount next to a yield or ratio fix (`+4–6 g`, `Ratio −1`); empty
/// for the rest.
String fixAmount(AppLocalizations l10n, TasteFix fix) {
  final (lo, hi) = yieldStepDg(fix.size);
  final grams = l10n.brewGrams('${l10n.tenths(lo)}–${l10n.tenths(hi)}');
  final ratio = l10n.tenths(ratioStepX10(fix.size));
  return switch (fix.action) {
    FixAction.longerYield => '+$grams',
    FixAction.shorterYield => '−$grams',
    FixAction.moreWater => l10n.fixShortRatio('+$ratio'),
    FixAction.lessWater => l10n.fixShortRatio('−$ratio'),
    _ => '',
  };
}

/// The cheat sheet's arrows: a yellow disc for the grind (↗ finer,
/// ↙ coarser, since grind moves extraction and body together) and an
/// orange disc for yield or ratio (↓ longer / more water, ↑ shorter /
/// less water, since it only moves body). Decorative: the cell or card
/// it sits on says the same in words.
class FixBadge extends StatelessWidget {
  const FixBadge({required this.fix, this.size = 22, super.key});

  final TasteFix fix;
  final double size;

  /// Whether [fix] has a badge (channeling and the sweet spot have none).
  static bool hasBadge(TasteFix fix) => glyph(fix.action) != null;

  static (IconData, Color)? glyph(FixAction a) => switch (a) {
    FixAction.grindFiner => (Icons.north_east_rounded, DialInColors.yellow),
    FixAction.grindCoarser => (Icons.south_west_rounded, DialInColors.yellow),
    FixAction.longerYield ||
    FixAction.moreWater => (Icons.south_rounded, DialInColors.orange),
    FixAction.shorterYield ||
    FixAction.lessWater => (Icons.north_rounded, DialInColors.orange),
    FixAction.sweetSpot || FixAction.puckPrep || FixAction.evenBed => null,
  };

  @override
  Widget build(BuildContext context) {
    final g = glyph(fix.action);
    if (g == null) return const SizedBox.shrink();
    return ArrowDisc(icon: g.$1, color: g.$2, size: size);
  }
}

/// A round, ink-outlined disc with an arrow: the cheat sheet's fix mark.
class ArrowDisc extends StatelessWidget {
  const ArrowDisc({
    required this.icon,
    required this.color,
    this.size = 22,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 0.9,
          colors: [Color.lerp(color, Colors.white, 0.45)!, color],
        ),
        border: Border.all(color: DialInColors.ink, width: size / 14),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.66,
        color: DialInColors.ink,
        weight: 800,
      ),
    ),
  );
}
