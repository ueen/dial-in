import 'dart:convert';

import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final recipe = FilterTemplate.aeroPress.recipe().copyWith(
    name: 'Sunday Switch ☕ für zwei',
    pours: [
      ...FilterTemplate.aeroPress.recipe().pours.take(2),
      const Pour(
        atSeconds: 120,
        toGrams: 240,
        kind: PourKind.release,
        note: 'Open & let it drip',
      ),
    ],
  );

  test('round trip keeps every field, unicode included', () {
    final payload = RecipeCodec.encode(recipe);
    expect(payload, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
    expect(RecipeCodec.decode(payload), recipe);
  });

  test('every template round-trips', () {
    for (final t in FilterTemplate.values) {
      final r = t.recipe();
      expect(RecipeCodec.decode(RecipeCodec.encode(r)), r, reason: t.name);
    }
  });

  test('the payload is short enough for a small QR code', () {
    for (final t in FilterTemplate.values) {
      final payload = RecipeCodec.encode(t.recipe());
      expect(payload.length, lessThan(240), reason: t.name);
    }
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
