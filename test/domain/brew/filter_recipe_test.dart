import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FilterRecipe recipe() => FilterRecipe(
    name: 'Mine',
    doseDg: 150,
    waterG: 250,
    tempC: 94,
    prep: 'Rinse the filter',
    steps: const [
      RecipeStep('Bloom with {2 coffee}g', 45, toGrams: 30),
      RecipeStep('Pour up to {0.6 water}g', 30, toGrams: 150),
      RecipeStep('Swirl', 5),
      RecipeStep('Pour up to {water}g', 30, toGrams: 250),
      RecipeStep('Let it drip', 90),
    ],
  );

  group('FilterRecipe', () {
    test('clamps amounts, temperature and texts', () {
      final r = FilterRecipe(
        name: '  ${'x' * 100}  ',
        method: '   ',
        doseDg: 1,
        waterG: 99999,
        tempC: 120,
        prep: 'p' * 900,
        steps: [
          for (var i = 0; i < 40; i++) RecipeStep('s' * 400, i == 0 ? 0 : 5000),
        ],
      );
      expect(r.name.length, FilterRecipe.maxName);
      expect(r.method, 'v60');
      expect(r.doseDg, FilterRecipe.minDoseDg);
      expect(r.waterG, FilterRecipe.maxWaterG);
      expect(r.tempC, FilterRecipe.maxTempC);
      expect(r.prep.length, FilterRecipe.maxPrep);
      expect(r.steps, hasLength(FilterRecipe.maxSteps));
      expect(r.steps.first.text.length, FilterRecipe.maxText);
      expect(r.steps.first.seconds, 1);
      expect(r.steps.last.seconds, FilterRecipe.maxStepSeconds);
    });

    test('the water after a step never goes down or past the total', () {
      final r = FilterRecipe(
        doseDg: 150,
        waterG: 250,
        steps: const [
          RecipeStep('a', 10, toGrams: 100),
          RecipeStep('b', 10, toGrams: 50),
          RecipeStep('c', 10),
          RecipeStep('d', 10, toGrams: 400),
        ],
      );
      expect([for (final s in r.steps) s.toGrams], [100, 100, null, 250]);
    });

    test('title falls back to the brewer', () {
      expect(recipe().title, 'Mine');
      expect(recipe().copyWith(name: '', method: 'chemex').title, 'Chemex');
      expect(
        recipe().copyWith(name: '', method: 'Tricolate').title,
        'Tricolate',
      );
    });

    test('times add up step by step', () {
      final r = recipe();
      expect(r.totalSeconds, 200);
      expect(r.startOf(0), 0);
      expect(r.startOf(1), 45);
      expect(r.startOf(4), 110);
      expect(r.startOf(99), 200);
      expect(r.pouredG, 250);
      expect(
        FilterRecipe(doseDg: 150, waterG: 250, steps: const []).pouredG,
        0,
      );
    });

    test('fill works the amounts out for this coffee and water', () {
      final r = recipe();
      expect(r.fill('Bloom with {2 coffee}g'), 'Bloom with 30g');
      expect(r.fill('Pour up to {0.6 water}g'), 'Pour up to 150g');
      expect(
        r.fill('{coffee} g coffee, {water} g water'),
        '15 g coffee, 250 g water',
      );
      expect(r.withDose(165).fill('{coffee}'), '16.5');
      expect(FilterRecipe.hasAmount('Pour {0.4 water}g'), isTrue);
      expect(FilterRecipe.hasAmount('Swirl'), isFalse);
    });

    test('water scales the pours; coffee leaves them', () {
      final more = recipe().withWater(500);
      expect(more.waterG, 500);
      expect(
        [for (final s in more.steps) s.toGrams],
        [60, 300, null, 500, null],
      );
      expect(more.doseDg, 150);

      final stronger = recipe().withDose(200);
      expect(stronger.doseDg, 200);
      expect(stronger.waterG, 250);
      expect(stronger.steps, recipe().steps);
    });

    test('scaledTo keeps the ratio', () {
      final r = recipe().scaledTo(300);
      expect(r.doseDg, 300);
      expect(r.waterG, 500);
      expect(r.ratioX10, recipe().ratioX10);
      expect(r.steps[1].toGrams, 300);
    });

    test('yield and ratio come from the water', () {
      final r = recipe();
      expect(r.yieldDg, 2500);
      expect(r.ratioX10, 167);
    });

    test('equal recipes are equal', () {
      expect(recipe(), recipe());
      expect(recipe().hashCode, recipe().hashCode);
      expect(recipe().copyWith(tempC: 90), isNot(recipe()));
    });
  });

  group('BrewMethods', () {
    test('labels known brewers and keeps typed ones', () {
      expect(BrewMethods.label('v60'), 'V60');
      expect(BrewMethods.label('Tricolate'), 'Tricolate');
    });

    test('keyOf finds known brewers however they are typed', () {
      expect(BrewMethods.keyOf(' AeroPress '), 'aeropress');
      expect(BrewMethods.keyOf('hario switch'), 'switch');
      expect(BrewMethods.keyOf('French-Press'), 'frenchpress');
      expect(BrewMethods.keyOf(' Tricolate '), 'Tricolate');
    });

    test('order puts known brewers first', () {
      expect(BrewMethods.order('v60'), 0);
      expect(BrewMethods.order('kalita'), 1);
      expect(BrewMethods.order('Tricolate'), BrewMethods.names.length);
    });
  });

  group('seed recipes', () {
    final seeds = seedRecipes();

    test("are Hoffmann's, named and runnable", () {
      expect(seeds, hasLength(10));
      expect(seeds.every((r) => r.name.contains('Hoffmann')), isTrue);
      for (final r in seeds) {
        expect(r.name, isNotEmpty);
        expect(r.steps, isNotEmpty, reason: r.name);
        expect(r.totalSeconds, greaterThan(0), reason: r.name);
      }
    });

    test('names are unique', () {
      expect({for (final r in seeds) r.name}, hasLength(seeds.length));
    });

    test('Hoffmann one cup comes first, with its pre-wet', () {
      final r = seeds.first;
      expect(r.name, 'James Hoffmann V60 - One cup recipe');
      expect(r.doseDg, 150);
      expect(r.waterG, 250);
      expect(r.fill(r.steps.first.text), contains('50g'));
      expect(r.steps.first.toGrams, 50);
    });
  });
}
