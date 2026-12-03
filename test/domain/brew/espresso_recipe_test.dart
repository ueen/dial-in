import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const r = EspressoRecipe.standard; // 16 g, 1:2, 32 g

  group('In↔Ratio linked (keep dose)', () {
    const link = ChainLink.inRatio;

    test('edit In → Out = In × R', () {
      expect(r.withDose(180), const EspressoRecipe.exact(180, 20, 360));
    });

    test('edit Ratio → Out = In × R', () {
      expect(r.withRatio(25, link), const EspressoRecipe.exact(160, 25, 400));
    });

    test('edit Out → In = Out ÷ R', () {
      expect(r.withYield(400), const EspressoRecipe.exact(200, 20, 400));
    });
  });

  group('Ratio↔Out linked (keep yield)', () {
    const link = ChainLink.ratioOut;

    test('edit Ratio → In = Out ÷ R', () {
      expect(r.withRatio(25, link), const EspressoRecipe.exact(128, 25, 320));
    });

    test('edit Out → In = Out ÷ R', () {
      expect(r.withYield(360), const EspressoRecipe.exact(180, 20, 360));
    });

    test('edit In → Out = In × R', () {
      expect(r.withDose(170), const EspressoRecipe.exact(170, 20, 340));
    });
  });

  test('the ratio only changes when edited directly', () {
    var x = r;
    for (final dg in [171, 183, 95, 222]) {
      x = x.withDose(dg).withYield(dg * 2 + 7);
      expect(x.ratioX10, 20);
    }
  });

  test('values are clamped to their limits', () {
    final tiny = r.withDose(0);
    expect(tiny.doseDg, EspressoRecipe.minDoseDg);
    final huge = r.withRatio(999, ChainLink.inRatio);
    expect(huge.ratioX10, EspressoRecipe.maxRatioX10);
    // Keep yield, but In would drop below its limit: Out follows In.
    final short = EspressoRecipe(doseDg: 30, ratioX10: 10).withRatio(
      60,
      ChainLink.ratioOut,
    );
    expect(short.doseDg, EspressoRecipe.minDoseDg);
    expect(short.yieldDg, 180);
  });

  test('presets and roast defaults follow the cheat sheet', () {
    expect(EspressoPreset.normale.ratioX10, 20);
    expect(EspressoPreset.turbo.coarser, isTrue);
    expect(EspressoPreset.turbo.seconds, (min: 10, max: 15));
    expect(RoastDefaults.of(RoastBand.light).tempC, (min: 94, max: 96));
    expect(RoastDefaults.of(RoastBand.dark).tempC, (min: 90, max: 92));
    expect(RoastDefaults.of(null).recipe, r);
    for (final band in RoastBand.values) {
      final d = RoastDefaults.of(band);
      expect(d.ratioX10, inInclusiveRange(d.ratioRange.min, d.ratioRange.max));
      expect(d.recipe.doseDg, 160);
    }
  });

  group('EspressoDraft', () {
    test('knows its preset and marks edits', () {
      const d = EspressoDraft(recipe: r);
      expect(d.preset, EspressoPreset.normale);
      expect(d.edited, isFalse);
      final turbo = d.withPreset(EspressoPreset.turbo);
      expect(turbo.preset, EspressoPreset.turbo);
      expect(turbo.recipe.yieldDg, 480);
      expect(turbo.edited, isTrue);
      expect(turbo.withRatio(23).preset, isNull);
    });

    test('a link change keeps the recipe and is not an edit', () {
      const d = EspressoDraft(recipe: r);
      final linked = d.withLink(ChainLink.ratioOut);
      expect(linked.recipe, r);
      expect(linked.edited, isFalse);
      expect(
        linked.withRatio(25).recipe,
        const EspressoRecipe.exact(128, 25, 320),
      );
    });
  });
}
