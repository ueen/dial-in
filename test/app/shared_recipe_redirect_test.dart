import 'package:dial_in/app/router.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/brew/recipe_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final payload = RecipeCodec.encode(FilterTemplate.chemex.recipe());

  test('dialin://r/<payload> arrives as /<payload> and is redirected', () {
    expect(
      sharedRecipeRedirect(Uri.parse('/$payload')),
      Routes.sharedRecipe(payload),
    );
  });

  test('app routes and the shared route itself stay put', () {
    for (final path in ['/', '/brew', '/beans', '/styles', '/r/$payload']) {
      expect(sharedRecipeRedirect(Uri.parse(path)), isNull, reason: path);
    }
  });

  test('a segment that is no recipe stays put', () {
    expect(sharedRecipeRedirect(Uri.parse('/AAAAAAAAAAAA')), isNull);
  });
}
