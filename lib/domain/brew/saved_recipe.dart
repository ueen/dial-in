import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// A filter recipe in the user's library.
@immutable
class SavedRecipe {
  const SavedRecipe({
    required this.id,
    required this.recipe,
    required this.updatedAt,
    this.uses = 0,
    this.lastUsedAt,
  });

  final int id;
  final FilterRecipe recipe;
  final DateTime updatedAt;

  /// Brews started with it.
  final int uses;
  final DateTime? lastUsedAt;

  /// Most used first, then the last used, then as the library lists them.
  static int byUse(SavedRecipe a, SavedRecipe b) {
    final uses = b.uses.compareTo(a.uses);
    if (uses != 0) return uses;
    final at = (b.lastUsedAt?.millisecondsSinceEpoch ?? 0).compareTo(
      a.lastUsedAt?.millisecondsSinceEpoch ?? 0,
    );
    return at != 0 ? at : a.id.compareTo(b.id);
  }

  @override
  bool operator ==(Object other) =>
      other is SavedRecipe &&
      other.id == id &&
      other.recipe == recipe &&
      other.updatedAt == updatedAt &&
      other.uses == uses &&
      other.lastUsedAt == lastUsedAt;

  @override
  int get hashCode => Object.hash(id, recipe, updatedAt, uses, lastUsedAt);
}
