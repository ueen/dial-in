import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sour = Extraction.sour;
  const balanced = Extraction.balanced;
  const bitter = Extraction.bitter;
  const strong = Strength.strong;
  const medium = Strength.medium;
  const weak = Strength.weak;

  TasteFix espresso(Extraction e, Strength s) =>
      TasteFix.of(BrewMethod.espresso, CupTaste(e, s));
  TasteFix filter(Extraction e, Strength s) =>
      TasteFix.of(BrewMethod.filter, CupTaste(e, s));

  group('espresso follows the cheat sheet', () {
    test('thick row: longer yield, or coarser when bitter', () {
      expect(
        espresso(sour, strong),
        const TasteFix(FixAction.longerYield, size: FixSize.big),
      );
      expect(
        espresso(balanced, strong),
        const TasteFix(FixAction.longerYield, size: FixSize.small),
      );
      expect(espresso(bitter, strong), const TasteFix(FixAction.grindCoarser));
    });

    test('silky row: finer · sweet spot · coarser', () {
      expect(espresso(sour, medium), const TasteFix(FixAction.grindFiner));
      expect(espresso(balanced, medium), const TasteFix(FixAction.sweetSpot));
      expect(espresso(bitter, medium), const TasteFix(FixAction.grindCoarser));
    });

    test('watery row: finer when sour, else shorter yield', () {
      expect(espresso(sour, weak), const TasteFix(FixAction.grindFiner));
      expect(
        espresso(balanced, weak),
        const TasteFix(FixAction.shorterYield, size: FixSize.small),
      );
      expect(
        espresso(bitter, weak),
        const TasteFix(FixAction.shorterYield, size: FixSize.big),
      );
    });

    test('sour and bitter at once: puck prep, grind stays', () {
      final fix = TasteFix.of(BrewMethod.espresso, const Channeling());
      expect(fix.action, FixAction.puckPrep);
      expect(fix.action.changesGrind, isFalse);
    });
  });

  group('filter follows the approved table', () {
    test('strong row: more water, or coarser when bitter', () {
      expect(
        filter(sour, strong),
        const TasteFix(FixAction.moreWater, size: FixSize.big),
      );
      expect(
        filter(balanced, strong),
        const TasteFix(FixAction.moreWater, size: FixSize.small),
      );
      expect(
        filter(bitter, strong),
        const TasteFix(FixAction.grindCoarser, tip: FixTip.alsoWeaker),
      );
    });

    test('medium row: grind, with the temperature as a tip', () {
      expect(
        filter(sour, medium),
        const TasteFix(FixAction.grindFiner, tip: FixTip.hotterWater),
      );
      expect(filter(balanced, medium), const TasteFix(FixAction.sweetSpot));
      expect(
        filter(bitter, medium),
        const TasteFix(FixAction.grindCoarser, tip: FixTip.coolerWater),
      );
    });

    test('weak row: finer when sour, else less water', () {
      expect(
        filter(sour, weak),
        const TasteFix(FixAction.grindFiner, tip: FixTip.alsoStronger),
      );
      expect(
        filter(balanced, weak),
        const TasteFix(FixAction.lessWater, size: FixSize.small),
      );
      expect(
        filter(bitter, weak),
        const TasteFix(FixAction.lessWater, size: FixSize.big),
      );
    });

    test('sour and bitter at once: an even bed', () {
      expect(
        TasteFix.of(BrewMethod.filter, const Channeling()).action,
        FixAction.evenBed,
      );
    });
  });

  test('every cell has exactly one fix, and only the middle is sweet', () {
    for (final method in BrewMethod.values) {
      for (final e in Extraction.values) {
        for (final s in Strength.values) {
          final taste = CupTaste(e, s);
          expect(
            TasteFix.of(method, taste).action == FixAction.sweetSpot,
            taste.isSweetSpot,
            reason: '$method $taste',
          );
        }
      }
    }
  });

  group('grind after a fix', () {
    const scale = GrinderScale(); // finer towards lower numbers
    const tpc = GrinderScale.ticksPerClick;

    test('finer moves towards the fine end by the step', () {
      const fix = TasteFix(FixAction.grindFiner);
      expect(fix.grindAfter(scale, 7 * tpc), 6 * tpc);
      expect(fix.grindAfter(scale, 7 * tpc, stepClicks: 2), 5 * tpc);
    });

    test('coarser moves the other way', () {
      const fix = TasteFix(FixAction.grindCoarser);
      expect(fix.grindAfter(scale, 7 * tpc), 8 * tpc);
    });

    test('the direction follows the grinder', () {
      const up = GrinderScale(higherIsFiner: true);
      expect(
        const TasteFix(FixAction.grindFiner).grindAfter(up, 7 * tpc),
        8 * tpc,
      );
    });

    test('a position between clicks keeps its offset', () {
      const fix = TasteFix(FixAction.grindFiner);
      expect(fix.grindAfter(scale, 7 * tpc + 2), 6 * tpc + 2);
    });

    test('stays inside the range', () {
      const tiny = GrinderScale(maxTurns: 1);
      expect(
        const TasteFix(FixAction.grindFiner).grindAfter(tiny, tiny.minTicks),
        tiny.minTicks,
      );
    });

    test('other fixes leave the grind alone', () {
      for (final action in FixAction.values.where((a) => !a.changesGrind)) {
        expect(TasteFix(action).grindAfter(scale, 7 * tpc), isNull);
      }
    });
  });

  test('tastes round-trip through their storage code', () {
    final all = <Taste>[
      const Channeling(),
      for (final e in Extraction.values)
        for (final s in Strength.values) CupTaste(e, s),
    ];
    for (final taste in all) {
      expect(Taste.fromCode(taste.code), taste);
    }
  });
}
