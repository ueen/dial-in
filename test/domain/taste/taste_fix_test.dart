import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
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

  group('turbo', () {
    TasteFix turbo(Extraction e, Strength s) =>
        TasteFix.of(BrewMethod.espresso, CupTaste(e, s), turbo: true);

    test('sour runs longer first', () {
      expect(
        turbo(sour, medium),
        const TasteFix(
          FixAction.longerYield,
          tip: FixTip.turboLongerFirst,
          step: 50,
        ),
      );
    });

    test('sour and watery goes finer, with the clog warning', () {
      expect(
        turbo(sour, weak),
        const TasteFix(
          FixAction.grindFiner,
          tip: FixTip.turboClogs,
          dose: DoseChange.more,
        ),
      );
    });

    test('everything else follows the cheat sheet', () {
      for (final e in Extraction.values) {
        for (final s in Strength.values) {
          if (e == sour && s != strong) continue;
          expect(turbo(e, s), espresso(e, s), reason: '$e $s');
        }
      }
    });

    test('channeling stays puck prep', () {
      expect(
        TasteFix.of(BrewMethod.espresso, const Channeling(), turbo: true),
        const TasteFix(FixAction.puckPrep),
      );
    });
  });

  group('espresso follows the cheat sheet', () {
    test('thick row: longer yield, or coarser when bitter', () {
      expect(
        espresso(sour, strong),
        const TasteFix(FixAction.longerYield, step: 50),
      );
      expect(
        espresso(balanced, strong),
        const TasteFix(
          FixAction.longerYield,
          step: 30,
          dose: DoseChange.less,
        ),
      );
      expect(
        espresso(bitter, strong),
        const TasteFix(FixAction.grindCoarser, dose: DoseChange.less),
      );
    });

    test('silky row: finer · sweet spot · coarser', () {
      expect(espresso(sour, medium), const TasteFix(FixAction.grindFiner));
      expect(espresso(balanced, medium), const TasteFix(FixAction.sweetSpot));
      expect(espresso(bitter, medium), const TasteFix(FixAction.grindCoarser));
    });

    test('watery row: finer when sour, else shorter yield', () {
      expect(
        espresso(sour, weak),
        const TasteFix(FixAction.grindFiner, dose: DoseChange.more),
      );
      expect(
        espresso(balanced, weak),
        const TasteFix(
          FixAction.shorterYield,
          step: -30,
          dose: DoseChange.more,
        ),
      );
      expect(
        espresso(bitter, weak),
        const TasteFix(FixAction.shorterYield, step: -50),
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
        const TasteFix(FixAction.moreWater, step: 10),
      );
      expect(
        filter(balanced, strong),
        const TasteFix(FixAction.moreWater, step: 5),
      );
      expect(
        filter(bitter, strong),
        const TasteFix(
          FixAction.grindCoarser,
          tip: FixTip.alsoWeaker,
          dose: DoseChange.less,
        ),
      );
    });

    test('medium row: grind, with the temperature as a tip', () {
      expect(
        filter(sour, medium),
        const TasteFix(
          FixAction.grindFiner,
          tip: FixTip.hotterWater,
          dose: DoseChange.more,
        ),
      );
      expect(filter(balanced, medium), const TasteFix(FixAction.sweetSpot));
      expect(
        filter(bitter, medium),
        const TasteFix(
          FixAction.grindCoarser,
          tip: FixTip.coolerWater,
          dose: DoseChange.less,
        ),
      );
    });

    test('weak row: finer when sour, else less water', () {
      expect(
        filter(sour, weak),
        const TasteFix(
          FixAction.grindFiner,
          tip: FixTip.alsoStronger,
          dose: DoseChange.more,
        ),
      );
      expect(
        filter(balanced, weak),
        const TasteFix(FixAction.lessWater, step: -5),
      );
      expect(
        filter(bitter, weak),
        const TasteFix(FixAction.lessWater, step: -10),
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

    test('the step is signed like the numbers move', () {
      const up = GrinderScale(higherIsFiner: true);
      const finer = TasteFix(FixAction.grindFiner);
      const coarser = TasteFix(FixAction.grindCoarser);
      expect(finer.numberDirection(scale), -1);
      expect(coarser.numberDirection(scale), 1);
      expect(finer.numberDirection(up), 1);
      expect(const TasteFix(FixAction.sweetSpot).numberDirection(scale), 0);
    });

    test('the direction follows the grinder', () {
      const up = GrinderScale(higherIsFiner: true);
      expect(
        const TasteFix(FixAction.grindFiner).grindAfter(up, 7 * tpc),
        8 * tpc,
      );
    });

    test('from between clicks, the suggestion is a whole click', () {
      const fix = TasteFix(FixAction.grindFiner);
      expect(fix.grindAfter(scale, 7 * tpc + 1), 6 * tpc);
      expect(fix.grindAfter(scale, 7 * tpc + 3), 7 * tpc);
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

  group('recipe after a yield or ratio fix', () {
    test('espresso keeps the dose and moves the yield', () {
      final after = espresso(sour, strong).recipeAfter(EspressoRecipe.standard);
      expect(after, (yieldDg: 370, ratioX10: 23));
      expect(
        espresso(balanced, weak).recipeAfter(EspressoRecipe.standard),
        (yieldDg: 290, ratioX10: 18),
      );
    });

    test('filter keeps the coffee and moves the ratio', () {
      final v60 = seedRecipes().first; // 15 g · 250 g
      expect(
        filter(balanced, strong).recipeAfter(v60),
        (yieldDg: 2580, ratioX10: v60.ratioX10 + 5),
      );
    });

    test('other fixes leave the recipe alone', () {
      expect(
        espresso(sour, medium).recipeAfter(EspressoRecipe.standard),
        isNull,
      );
      expect(
        espresso(balanced, medium).recipeAfter(EspressoRecipe.standard),
        isNull,
      );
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
