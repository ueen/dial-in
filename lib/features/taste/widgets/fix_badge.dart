import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:flutter/material.dart';

/// The cheat sheet's arrows: a yellow disc for the grind (↗ finer,
/// ↙ coarser, since grind moves extraction and body together) and an
/// orange disc for yield or water (↓ longer / more water, ↑ shorter /
/// less water, since it only moves body); a latte disc with + or − for the
/// dose alternative. Decorative: the cell or card
/// it sits on says the same in words.
class FixBadge extends StatelessWidget {
  const FixBadge({required this.fix, this.size = 22, super.key});

  final TasteFix fix;
  final double size;

  /// Whether [fix] has a badge (channeling and the sweet spot have none).
  static bool hasBadge(TasteFix fix) => glyph(fix.action) != null;

  /// The yield arrow leans a little, as on the cheat sheet (radians).
  static const yieldTilt = 0.3;

  static (IconData, Color)? glyph(FixAction a) => switch (a) {
    FixAction.grindFiner => (Icons.north_east_rounded, DialInColors.yellow),
    FixAction.grindCoarser => (Icons.south_west_rounded, DialInColors.yellow),
    FixAction.longerYield ||
    FixAction.moreWater => (Icons.south_rounded, DialInColors.orange),
    FixAction.shorterYield ||
    FixAction.lessWater => (Icons.north_rounded, DialInColors.orange),
    FixAction.moreDose => (Icons.add_rounded, DialInColors.latte),
    FixAction.lessDose => (Icons.remove_rounded, DialInColors.latte),
    FixAction.sweetSpot || FixAction.puckPrep || FixAction.evenBed => null,
  };

  @override
  Widget build(BuildContext context) {
    final g = glyph(fix.action);
    if (g == null) return const SizedBox.shrink();
    return ArrowDisc(
      icon: g.$1,
      color: g.$2,
      size: size,
      turn: g.$2 == DialInColors.orange ? yieldTilt : 0,
    );
  }
}

/// A round, ink-outlined disc with an arrow: the cheat sheet's fix mark.
class ArrowDisc extends StatelessWidget {
  const ArrowDisc({
    required this.icon,
    required this.color,
    this.size = 22,
    this.turn = 0,
    super.key,
  });

  final IconData icon;
  final Color color;
  final double size;

  /// How far the arrow leans, in radians.
  final double turn;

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
      child: Transform.rotate(
        angle: turn,
        child: Icon(
          icon,
          size: size * 0.66,
          color: DialInColors.ink,
          weight: 800,
        ),
      ),
    ),
  );
}
