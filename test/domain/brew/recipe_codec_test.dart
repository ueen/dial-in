import 'dart:convert';

import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:dial_in/domain/brew/seed_recipes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final recipe = FilterRecipe(
    name: 'Sunday Switch ☕ für zwei',
    method: 'switch',
    doseDg: 165,
    waterG: 260,
    tempC: 96,
    prep: 'Rinse the paper, close the valve',
    steps: const [
      RecipeStep('Bloom with {2 coffee}g', 40, toGrams: 33),
      RecipeStep('Pour up to {water}g', 30, toGrams: 260),
      RecipeStep('Open & let it drip', 90),
    ],
  );

  test('round trip keeps every field, unicode included', () {
    final payload = RecipeCodec.encode(recipe);
    expect(payload, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
    expect(RecipeCodec.decode(payload), recipe);
  });

  test('every seed recipe round-trips', () {
    for (final r in seedRecipes()) {
      expect(RecipeCodec.decode(RecipeCodec.encode(r)), r, reason: r.name);
    }
  });

  test('the payload fits a QR code', () {
    for (final r in seedRecipes()) {
      // A version 25 QR code (M) holds ~1,200 bytes; ours stay well below.
      expect(RecipeCodec.encode(r).length, lessThan(1200), reason: r.name);
    }
  });

  test("the JSON is in Timer.Coffee's shape", () {
    final json = RecipeCodec.toJson(recipe);
    expect(json['brewing_method_id'], 'switch');
    expect(json['coffee_amount'], 16.5);
    expect(json['water_amount'], 260);
    final steps = json['steps']! as List<Object?>;
    expect(
      (steps.first! as Map)['description'],
      'Bloom with (2 x <final_coffee_amount>)g',
    );
    expect((steps.first! as Map)['time'], '40');
  });

  test("imports Timer.Coffee's own records", () {
    final json = {
      'id': 'x',
      'brewing_method_id': 'v60',
      'coffee_amount': 15,
      'water_amount': '250',
      'water_temp': 95,
      'recipe_localization': [
        {'locale': 'de', 'name': 'Eine Tasse', 'grind_size': 'mittel'},
        {'locale': 'en', 'name': 'One cup', 'grind_size': 'medium-fine'},
      ],
      'steps': [
        {
          'locale': 'en',
          'step_order': 2,
          'description': 'Bloom with (0.2 x <final_water_amount>)g',
          'time': 45,
        },
        {
          'locale': 'en',
          'step_order': 1,
          'description': 'Rinse the filter',
          'time': 0,
        },
        {
          'locale': 'de',
          'step_order': 1,
          'description': 'Filter spülen',
          'time': 0,
        },
        {
          'locale': 'en',
          'step_order': 3,
          'description': 'Pour up to <final_water_amount>g',
          'time': '30',
        },
        {
          'locale': 'en',
          'step_order': 4,
          'description': 'Let it drip',
          'time': 60,
        },
      ],
    };
    final r = RecipeCodec.parse(jsonEncode(json))!;
    expect(r.name, 'One cup');
    expect(r.doseDg, 150);
    expect(r.waterG, 250);
    expect(r.tempC, 95);
    expect(r.prep, 'Medium-fine grind. Rinse the filter');
    expect(
      [for (final s in r.steps) s.text],
      [
        'Bloom with {0.2 water}g',
        'Pour up to {water}g',
        'Let it drip',
      ],
    );
    expect([for (final s in r.steps) s.toGrams], [50, 250, null]);
  });

  test('inferPours reads pours, fills and ice from the text', () {
    final steps = RecipeCodec.inferPours(
      const [
        RecipeStep('Add {0.2 water}g of ice', 5),
        RecipeStep('Pour {0.2 water}g', 10),
        RecipeStep('Swirl', 5),
        RecipeStep('Pour {0.4 water}g', 10),
        RecipeStep('Pour up to {water}g', 10),
      ],
      doseDg: 150,
      waterG: 250,
    );
    expect([for (final s in steps) s.toGrams], [null, 50, null, 150, 250]);
  });

  test('finds the recipe in links and in a whole shared message', () {
    final payload = RecipeCodec.encode(recipe);
    for (final text in [
      'dialin://r/$payload',
      'dialin:///r/$payload',
      'https://example.com/#/r/$payload',
      'https://example.com/r/$payload',
      'Sunday Switch\n11 g · 200 g water\n…\nOpen: dialin://r/$payload\n',
      '  $payload  ',
    ]) {
      expect(RecipeCodec.parse(text), recipe, reason: text);
    }
  });

  test('early payloads with a ratio instead of water still open', () {
    final json = {
      'v': 1,
      'm': 'v60',
      'd': 150,
      'r': 160,
      't': 93,
      'p': [
        [0, 240],
      ],
    };
    final old = base64Url
        .encode(utf8.encode(jsonEncode(json)))
        .replaceAll('=', '');
    final r = RecipeCodec.decode(old);
    expect(r?.doseDg, 150);
    expect(r?.waterG, 240);
  });

  test('garbage is no recipe', () {
    for (final text in [
      '',
      'hello world',
      'dialin://r/notavalidpayload',
      'https://example.com/#/r/eyJ2Ijo5OX0', // {"v":99}: from the future
      RecipeCodec.encode(recipe).substring(0, 20),
    ]) {
      expect(RecipeCodec.parse(text), isNull, reason: text);
    }
  });

  test('link puts the payload after the base', () {
    final link = RecipeCodec.link(recipe, 'dialin://r/');
    expect(link, startsWith('dialin://r/'));
    expect(RecipeCodec.parse(link), recipe);
  });
}
