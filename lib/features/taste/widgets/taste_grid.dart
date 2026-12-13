import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/core/widgets/chunky_surface.dart';
import 'package:dial_in/core/widgets/marked_text.dart';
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

/// The cheat sheet's 3×3 grid (CLAUDE.md §7): the extraction axis across,
/// the body / concentration axis down, and in each cell what the cup
/// tastes like, the one fix and its arrow. Each row sits in a tinted band
/// with its name (Thick · Silky · Watery) underneath, so the body axis
/// takes no width. A legend under the grid explains the arrows. Tapping a
/// cell picks it; the picked cell is yellow.
/// A cell's own colour (not picked): sour fades from lime, bitter from
/// grey-green, balanced is a light latte. The SCA flavour map: sourness and
/// bitterness are loudest in the strong cup and fade towards the weak one,
/// so the colour does too. The fix card wears it as well.
Color tasteTint(BuildContext context, CupTaste taste) {
  final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
  return switch (taste.extraction) {
    Extraction.balanced => Color.lerp(surface, DialInColors.latte, 0.32)!,
    Extraction.sour => Color.lerp(
      surface,
      DialInColors.lime,
      _intensity(taste.strength, 0.44),
    )!,
    Extraction.bitter => Color.lerp(
      surface,
      DialInColors.bitter,
      _intensity(taste.strength, 0.3),
    )!,
  };
}

class TasteGrid extends StatelessWidget {
  const TasteGrid({
    required this.method,
    required this.selected,
    required this.onPick,
    this.turbo = false,
    super.key,
  });

  final BrewMethod method;

  /// A turbo shot: the cells' badges follow its fixes.
  final bool turbo;
  final Taste? selected;
  final ValueChanged<Taste> onPick;

  static const _gap = 6.0;

  /// The band's inset; the cells add half a [_gap] on each side.
  static const _inset = 3.0;
  static const double _lead = _inset + _gap / 2;

  static const _axisStyle = TextStyle(
    fontFamily: DialInFonts.body,
    fontWeight: FontWeight.w500,
    fontSize: 11,
    color: DialInColors.caramel,
  );
  static const _axisTitle = TextStyle(
    fontFamily: DialInFonts.display,
    fontWeight: FontWeight.w800,
    fontSize: 11.5,
    letterSpacing: 1.6,
    color: DialInColors.caramel,
  );

  /// The band behind a row: more coffee for more body, water for watery.
  static Color bandColor(Strength s) => switch (s) {
    Strength.strong => Color.lerp(
      DialInColors.cream,
      DialInColors.caramel,
      0.3,
    )!,
    Strength.medium => Color.lerp(
      DialInColors.cream,
      DialInColors.latte,
      0.45,
    )!,
    // Pale, so it stays clear of the bitter column's green-grey.
    Strength.weak => Color.lerp(DialInColors.cream, DialInColors.water, 0.2)!,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _lead),
          child: _ExtractionAxis(
            under: l10n.tasteUnderExtracted,
            title: l10n.tasteAxisExtraction.toUpperCase(),
            over: l10n.tasteOverExtracted,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: Row(
            children: [
              for (final e in Extraction.values)
                Expanded(
                  child: Center(
                    child: _ColumnHeader(
                      label: l10n.extractionName(e),
                      color: tasteColor(e),
                      onDark: e == Extraction.bitter,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final s in Strength.values)
          Padding(
            padding: const EdgeInsets.only(bottom: _gap),
            child: _Band(
              color: bandColor(s),
              label: l10n.bodyName(s).toUpperCase(),
              axis: s == Strength.medium
                  ? l10n.tasteAxisBody.toUpperCase()
                  : null,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final e in Extraction.values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _gap / 2,
                          ),
                          child: _Cell(
                            method: method,
                            turbo: turbo,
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
          ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _lead),
          child: _Legend(method: method),
        ),
      ],
    );
  }
}

/// A tinted band around one row of cells, with the row's name under the
/// cells in a darker shade of the band (and, on the middle row, the axis
/// name at the end).
class _Band extends StatelessWidget {
  const _Band({
    required this.color,
    required this.label,
    required this.child,
    this.axis,
  });

  final Color color;
  final String label;
  final String? axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shade = Color.lerp(color, DialInColors.ink, 0.62)!;
    final axis = this.axis;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          TasteGrid._inset,
          7,
          TasteGrid._inset,
          4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            const SizedBox(height: 5),
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: DialInFonts.display,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                        height: 1.1,
                        letterSpacing: 1.2,
                        color: shade,
                      ),
                    ),
                    const Spacer(),
                    if (axis != null)
                      Flexible(
                        flex: 8,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                size: 12,
                                color: shade.withValues(alpha: 0.75),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                axis,
                                maxLines: 1,
                                style: TasteGrid._axisStyle.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 1,
                                  height: 1.1,
                                  color: shade.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `← under-extracted ——— EXTRACTION ——— over-extracted →`.
class _ExtractionAxis extends StatelessWidget {
  const _ExtractionAxis({
    required this.under,
    required this.title,
    required this.over,
  });

  final String under;
  final String title;
  final String over;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    Widget label(Widget child) => ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Center(
              child: Container(height: 1.5, color: DialInColors.caramel),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: label(
                    Row(
                      children: [
                        const Icon(
                          Icons.west_rounded,
                          size: 14,
                          color: DialInColors.caramel,
                        ),
                        const SizedBox(width: 3),
                        Text(under, style: TasteGrid._axisStyle),
                      ],
                    ),
                  ),
                ),
              ),
              label(Text(title, style: TasteGrid._axisTitle)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: label(
                    Row(
                      children: [
                        Text(over, style: TasteGrid._axisStyle),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.east_rounded,
                          size: 14,
                          color: DialInColors.caramel,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.02,
    child: ChunkySurface(
      color: color,
      radius: double.infinity,
      shadowOffset: const Offset(2, 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          style: TextStyle(
            fontFamily: DialInFonts.display,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 1.2,
            color: onDark ? DialInColors.cream : DialInColors.ink,
          ),
        ),
      ),
    ),
  );
}

/// How much of a taste colour a cell gets: [strong] in the strong row, then
/// two thirds and one third of it.
double _intensity(Strength s, double strong) => switch (s) {
  Strength.strong => strong,
  Strength.medium => strong * 0.62,
  Strength.weak => strong * 0.3,
};

class _Cell extends StatelessWidget {
  const _Cell({
    required this.method,
    required this.taste,
    required this.selected,
    required this.onPick,
    this.turbo = false,
  });

  final BrewMethod method;
  final bool turbo;
  final CupTaste taste;
  final bool selected;
  final ValueChanged<Taste> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sweet = taste.isSweetSpot;
    final tint = selected
        ? DialInColors.yellow
        : sweet
        ? DialInColors.roast
        : tasteTint(context, taste);
    final onDark = sweet && !selected;
    final ink = onDark ? DialInColors.cream : DialInColors.ink;
    final feel = l10n.tasteFeel(method, taste);
    final fix = TasteFix.of(method, taste, turbo: turbo);
    final cell = Pressable(
      onPressed: () => onPick(taste),
      selected: selected,
      semanticLabel: l10n.tasteGridSemantics(
        l10n.tasteName(method, taste),
        feel,
      ),
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: ChunkySurface(
          color: tint,
          radius: 12,
          swash: 0.5,
          // White on the dark sweet spot fights its cream text: softened.
          swashBlur: onDark ? 2.5 : 0,
          shadowOffset: selected
              ? const Offset(1, 1)
              : sweet
              ? const Offset(4, 4)
              : const Offset(3, 3),
          pressed: pressed,
          padding: const EdgeInsets.fromLTRB(8, 7, 5, 8),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        feel,
                        style: TextStyle(
                          fontFamily: DialInFonts.body,
                          fontWeight: FontWeight.w500,
                          fontSize: 11.5,
                          height: 1.2,
                          color: ink.withValues(alpha: 0.82),
                        ),
                      ),
                    ),
                    if (FixBadge.hasBadge(fix))
                      Padding(
                        padding: const EdgeInsets.only(left: 3),
                        child: FixBadge(fix: fix, size: 20),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.fixActionName(fix.action),
                  style: TextStyle(
                    fontFamily: DialInFonts.display,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    height: 1.1,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // The sweet spot sits a little askew, like a sticker.
    return sweet ? Transform.rotate(angle: -0.025, child: cell) : cell;
  }
}

/// `(↗) Grind pulls **extraction** and body  💧  (↓) Yield
/// fine-tunes **body**`, and under them how dose moves the flow.
class _Legend extends StatelessWidget {
  const _Legend({required this.method});

  final BrewMethod method;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final espresso = method == BrewMethod.espresso;
    const style = TextStyle(
      fontFamily: DialInFonts.body,
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.2,
      color: DialInColors.ink,
    );
    const bold = TextStyle(
      fontFamily: DialInFonts.display,
      fontWeight: FontWeight.w800,
      fontSize: 12.5,
    );
    const strong = TextStyle(fontWeight: FontWeight.w800);
    Widget half(IconData icon, Color color, String name, String what) => Row(
      children: [
        ArrowDisc(
          icon: icon,
          color: color,
          size: 18,
          turn: color == DialInColors.orange ? FixBadge.yieldTilt : 0,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$name ', style: bold),
                ...markedSpans(what, bold: strong),
              ],
            ),
            style: style,
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [
            Color.lerp(DialInColors.cream, DialInColors.yellow, 0.35)!,
            Color.lerp(DialInColors.cream, DialInColors.orange, 0.16)!,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: half(
                  Icons.north_east_rounded,
                  DialInColors.yellow,
                  l10n.tasteLegendGrind,
                  l10n.tasteLegendGrindText,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.water_drop_outlined,
                  size: 16,
                  color: DialInColors.caramel,
                ),
              ),
              Expanded(
                child: half(
                  Icons.south_rounded,
                  DialInColors.orange,
                  espresso ? l10n.tasteLegendYield : l10n.tasteLegendRatio,
                  espresso
                      ? l10n.tasteLegendYieldEspresso
                      : l10n.tasteLegendRatioFilter,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          // Dose acts through the flow, not the taste table: a lever to
          // know, never a fix of its own (ADR 0015).
          half(
            Icons.speed_rounded,
            DialInColors.latte,
            l10n.tasteLegendDose,
            espresso
                ? l10n.tasteLegendDoseEspresso
                : l10n.tasteLegendDoseFilter,
          ),
        ],
      ),
    );
  }
}
