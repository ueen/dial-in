import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PulsePlan', () {
    test('bloom, then equal pulses that end exactly at the water', () {
      final r = FilterRecipe.planned(
        doseDg: 150,
        waterG: 240,
        plan: const PulsePlan(),
      );
      expect(r.waterG, 240);
      expect(r.yieldDg, 2400);
      expect(r.pours.map((p) => p.atSeconds), [0, 45, 75, 105, 135]);
      // Bloom = 2.5 × 15 g; the rest in 4 equal pulses.
      expect(r.pours.map((p) => p.toGrams), [38, 89, 139, 190, 240]);
      expect(r.pours.first.kind, PourKind.bloom);
      expect(r.pours.skip(1).every((p) => p.kind == PourKind.pour), isTrue);
      expect(r.finishSeconds, 210);
      expect(r.pouredG, r.waterG);
    });

    test('no bloom starts the pulses at zero', () {
      final r = FilterRecipe.planned(
        doseDg: 200,
        waterG: 300,
        plan: const PulsePlan(bloomX10: 0, pulses: 2, intervalSeconds: 60),
      );
      expect(r.pours.map((p) => p.atSeconds), [0, 60]);
      expect(r.pours.map((p) => p.toGrams), [150, 300]);
      expect(r.finishSeconds, 0 + 2 * 60 + 45);
    });

    test('pulses are clamped to a sensible number', () {
      expect(const PulsePlan().copyWith(pulses: 0).pulses, 1);
      expect(const PulsePlan().copyWith(pulses: 99).pulses, 10);
    });
  });

  group('FilterRecipe', () {
    test('tidies pours: time order, water never drops or overflows', () {
      final r = FilterRecipe(
        doseDg: 100,
        waterG: 150,
        pours: const [
          Pour(atSeconds: 60, toGrams: 500),
          Pour(atSeconds: 0, toGrams: 30, kind: PourKind.bloom),
          Pour(atSeconds: 30, toGrams: 20),
          Pour(atSeconds: 40, toGrams: 999, kind: PourKind.swirl),
        ],
      );
      expect(r.pours.map((p) => p.atSeconds), [0, 30, 40, 60]);
      expect(r.pours.map((p) => p.toGrams), [30, 30, 30, 150]);
      expect(r.finishSeconds, 120, reason: 'default: a minute after the last');
    });

    test('a finish before the last pour moves after it', () {
      final r = FilterRecipe(
        doseDg: 150,
        waterG: 240,
        pours: const [Pour(atSeconds: 90, toGrams: 240)],
        finishSeconds: 30,
      );
      expect(r.finishSeconds, 95);
    });

    test('empty notes are dropped, long ones cut', () {
      final r = FilterRecipe(
        doseDg: 150,
        waterG: 240,
        pours: [
          const Pour(atSeconds: 0, toGrams: 40, note: '  '),
          Pour(atSeconds: 30, toGrams: 240, note: 'x' * 200),
        ],
      );
      expect(r.pours.first.note, isNull);
      expect(r.pours.last.note, hasLength(FilterRecipe.maxNote));
    });

    test('coffee edits keep the water; water edits scale the pours', () {
      final r = FilterTemplate.starter();
      final stronger = r.withDose(200);
      expect(stronger.doseDg, 200);
      expect(stronger.waterG, r.waterG);
      expect(stronger.pours, r.pours);
      final more = FilterTemplate.v60.recipe().withWater(600);
      expect(more.waterG, 600);
      expect(more.pours.map((p) => p.toGrams), [72, 72, 360, 600, 600, 600]);
      expect(r.withWater(99999).waterG, FilterRecipe.maxWaterG);
    });

    test('the ratio is worked out from coffee and water', () {
      expect(FilterTemplate.v60.recipe().ratioX10, 167);
      expect(FilterTemplate.aeroPress.recipe().ratioX10, 182);
    });

    test('equal by value', () {
      expect(FilterTemplate.v60.recipe(), FilterTemplate.v60.recipe());
      expect(
        FilterTemplate.v60.recipe(),
        isNot(FilterTemplate.v60.recipe().copyWith(tempC: 90)),
      );
    });
  });

  group('templates', () {
    test('every template is a complete recipe', () {
      for (final t in FilterTemplate.values) {
        for (final band in [null, ...RoastBand.values]) {
          final r = t.recipe(band);
          expect(r.pours, isNotEmpty, reason: t.name);
          expect(r.pouredG, r.waterG, reason: '${t.name} pours all water');
          expect(r.finishSeconds, greaterThan(r.pours.last.atSeconds));
        }
      }
    });

    test('the starter gives lighter roasts more and hotter water', () {
      final light = FilterTemplate.starter(RoastBand.light);
      final dark = FilterTemplate.starter(RoastBand.dark);
      expect(light.doseDg, dark.doseDg);
      expect(light.waterG, greaterThan(dark.waterG));
      expect(light.tempC, greaterThan(dark.tempC));
      expect(light.name, isEmpty);
    });

    test("Hoffmann's recipes keep their dose, water and timing", () {
      final one = FilterTemplate.v60OneCup.recipe();
      expect(one.doseDg, 150);
      expect(one.waterG, 250);
      expect(one.pours.map((p) => p.toGrams), [
        50,
        50,
        100,
        150,
        200,
        250,
        250,
      ]);
      expect(one.pours.where((p) => p.kind.addsWater).map((p) => p.atSeconds), [
        0,
        45,
        70,
        90,
        110,
      ]);
      expect(one.finishSeconds, 180);
      final v60 = FilterTemplate.v60.recipe();
      expect((v60.doseDg, v60.waterG), (300, 500));
      expect(v60.pours.map((p) => p.toGrams), [60, 60, 300, 500, 500, 500]);
      expect(v60.pours.map((p) => p.kind), [
        PourKind.bloom,
        PourKind.swirl,
        PourKind.pour,
        PourKind.pour,
        PourKind.stir,
        PourKind.swirl,
      ]);
      expect(v60.finishSeconds, 210);
      final aero = FilterTemplate.aeroPress.recipe();
      expect((aero.doseDg, aero.waterG), (110, 200));
      expect(aero.dripper, Dripper.aeroPress);
      expect(aero.pours.map((p) => p.kind), [
        PourKind.pour,
        PourKind.swirl,
        PourKind.press,
      ]);
      expect(PourKind.press.addsWater, isFalse);
      expect(aero.tempC, 95);
      expect(FilterTemplate.aeroPress.recipe(RoastBand.dark).tempC, 90);
    });
  });
}
