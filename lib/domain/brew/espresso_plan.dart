import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// The espresso recipe remembered for a bean: the last custom one brewed,
/// or the one Taste & Fix saved for the next shot. Brew's custom chip holds
/// it, and Brew starts from it when it is newer than the last shot.
@immutable
class EspressoPlan {
  const EspressoPlan({required this.recipe, required this.savedAt});

  final EspressoRecipe recipe;
  final DateTime savedAt;

  /// A recipe is custom when it is neither the roast's default nor one of
  /// the presets that leave it (ristretto, lungo, turbo).
  static bool isCustom(EspressoRecipe recipe, RoastBand? band) {
    if (recipe == RoastDefaults.of(band).recipe) return false;
    final preset = EspressoPreset.of(recipe.ratioX10);
    return preset == null || preset == EspressoPreset.normale;
  }

  /// `dose,ratio,yield,millis`, for the settings table.
  String get code =>
      '${recipe.doseDg},${recipe.ratioX10},${recipe.yieldDg},'
      '${savedAt.millisecondsSinceEpoch}';

  static EspressoPlan? decode(String? code) {
    final parts = code?.split(',').map(int.tryParse).toList();
    if (parts == null || parts.length != 4 || parts.contains(null)) {
      return null;
    }
    return EspressoPlan(
      recipe: EspressoRecipe.exact(parts[0]!, parts[1]!, parts[2]!),
      savedAt: DateTime.fromMillisecondsSinceEpoch(parts[3]!),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EspressoPlan &&
      other.recipe == recipe &&
      other.savedAt == savedAt;

  @override
  int get hashCode => Object.hash(recipe, savedAt);
}
