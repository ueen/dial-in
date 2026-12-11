import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// A bean's own coffee and water for a library recipe, as Taste & Fix
/// suggested them. The library recipe stays as it is; Brew starts from
/// these amounts when this bean picks that recipe.
@immutable
class FilterPlan {
  const FilterPlan({
    required this.doseDg,
    required this.waterG,
    required this.linked,
  });

  /// Coffee in decigrams.
  final int doseDg;
  final int waterG;

  /// Whether coffee and water moved together.
  final bool linked;

  /// The recipe with these amounts.
  FilterRecipe apply(FilterRecipe recipe) =>
      recipe.withWater(waterG).withDose(doseDg);

  /// `dose,water,linked`, for the settings table.
  String get code => '$doseDg,$waterG,${linked ? 1 : 0}';

  static FilterPlan? decode(String? code) {
    final parts = code?.split(',').map(int.tryParse).toList();
    if (parts == null || parts.length != 3 || parts.contains(null)) {
      return null;
    }
    return FilterPlan(
      doseDg: parts[0]!,
      waterG: parts[1]!,
      linked: parts[2] == 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FilterPlan &&
      other.doseDg == doseDg &&
      other.waterG == waterG &&
      other.linked == linked;

  @override
  int get hashCode => Object.hash(doseDg, waterG, linked);
}
