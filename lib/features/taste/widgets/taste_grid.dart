import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/pressable.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/features/taste/widgets/fix_badge.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The taste colours (CLAUDE.md §15.3): sour lime, bitter green-grey.
/// Reserved for Taste & Fix.
Color tasteColor(Extraction e) => switch (e) {
  Extraction.sour => DialInColors.lime,
  Extraction.balanced => DialInColors.latte,
  Extraction.bitter => DialInColors.bitter,
};

/// The cheat sheet's 3×3 grid (CLAUDE.md §7): extraction across, body or
/// strength down, each cell with the fix's arrow. Tapping a cell picks it;
/// the picked cell is yellow.
class TasteGrid extends StatelessWidget {
  const TasteGrid({
    required this.method,
    required this.selected,
    required this.onPick,
    super.key,
  });

  final BrewMethod method;
  final Taste? selected;
  final ValueChanged<Taste> onPick;

  static const _labelWidth = 24.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: _labelWidth),
            for (final e in Extraction.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
                  child: _ColumnHeader(
                    label: l10n.extractionName(e),
                    color: e == Extraction.balanced
                        ? Theme.of(context).colorScheme.surfaceContainerLowest
                        : tasteColor(e),
                    onDark: e == Extraction.bitter,
                  ),
                ),
              ),
          ],
        ),
        for (final s in Strength.values)
          Padding(
            padding: const EdgeInsets.only(top: _gap + 2),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _labelWidth,
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Center(
                        child: Text(
                          l10n.strengthName(method, s).toUpperCase(),
                          style: const TextStyle(
                            fontFamily: DialInFonts.display,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 1.2,
                            color: DialInColors.ink,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                  for (final e in Extraction.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _gap / 2,
                        ),
                        child: _Cell(
                          method: method,
                          taste: CupTaste(e, s),
                          selected: selected == CupTaste(e, s),
                          onPick: onPick,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({
    required this.label,
    required this.color,
    required this.onDark,
  });

  final String label;
  final Color color;
  final bool onDark;

  @override
  Widget build(BuildContext context) => ChunkySurface(
    color: color,
    radius: double.infinity,
    shadowOffset: const Offset(2, 2),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        style: TextStyle(
          fontFamily: DialInFonts.display,
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: 1,
          color: onDark ? DialInColors.cream : DialInColors.ink,
        ),
      ),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.method,
    required this.taste,
    required this.selected,
    required this.onPick,
  });

  final BrewMethod method;
  final CupTaste taste;
  final bool selected;
  final ValueChanged<Taste> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    final tint = switch (taste.extraction) {
      Extraction.sour => Color.lerp(surface, DialInColors.lime, 0.32)!,
      Extraction.balanced => surface,
      Extraction.bitter => Color.lerp(surface, DialInColors.bitter, 0.22)!,
    };
    final feel = l10n.tasteFeel(method, taste);
    final fix = TasteFix.of(method, taste);
    return Pressable(
      onPressed: () => onPick(taste),
      selected: selected,
      semanticLabel: l10n.tasteGridSemantics(
        l10n.tasteName(method, taste),
        feel,
      ),
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 82),
        child: ChunkySurface(
          color: selected ? DialInColors.yellow : tint,
          radius: 12,
          shadowOffset: selected ? const Offset(1, 1) : const Offset(3, 3),
          pressed: pressed,
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          child: ExcludeSemantics(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (taste.isSweetSpot)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: DialInColors.ink,
                      ),
                    ),
                  Text(
                    feel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: DialInFonts.body,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      height: 1.15,
                      color: DialInColors.ink,
                    ),
                  ),
                  if (FixBadge.hasBadge(fix)) ...[
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: FixBadge(fix: fix),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
