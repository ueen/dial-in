import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// A filter recipe in the user's library.
@immutable
class SavedRecipe {
  const SavedRecipe({
    required this.id,
    required this.recipe,
    required this.updatedAt,
  });

  final int id;
  final FilterRecipe recipe;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is SavedRecipe &&
      other.id == id &&
      other.recipe == recipe &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(id, recipe, updatedAt);
}
