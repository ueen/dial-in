import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:meta/meta.dart';

/// How a brew process ended (CLAUDE.md §16.5).
enum BrewOutcome {
  /// "Finish": the cup was good. Its grind counts as good.
  finished,

  /// "Fix taste": handed to Taste & Fix.
  tasting,
}

/// One brew: the grind it used, the recipe and what happened. Grind → Brew
/// → Taste is one process; the brew is its record.
@immutable
class Brew {
  const Brew({
    required this.id,
    required this.method,
    required this.recipe,
    required this.brewedAt,
    this.beanId,
    this.grinderId,
    this.grindTicks,
    this.shotTime,
    this.outcome,
  });

  final int id;
  final int? beanId;
  final int? grinderId;
  final BrewMethod method;

  /// The grinder position used, in ticks; `null` without a grinder.
  final int? grindTicks;

  /// An [EspressoRecipe] or a [FilterRecipe], by [method].
  final BrewRecipe recipe;

  /// Measured with the shot timer (espresso) or the brew guide (filter), if
  /// it ran.
  final Duration? shotTime;
  final BrewOutcome? outcome;
  final DateTime brewedAt;

  bool get isGood => outcome == BrewOutcome.finished;

  EspressoRecipe? get espresso => switch (recipe) {
    final EspressoRecipe r => r,
    _ => null,
  };

  FilterRecipe? get filter => switch (recipe) {
    final FilterRecipe r => r,
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is Brew &&
      other.id == id &&
      other.beanId == beanId &&
      other.grinderId == grinderId &&
      other.method == method &&
      other.grindTicks == grindTicks &&
      other.recipe == recipe &&
      other.shotTime == shotTime &&
      other.outcome == outcome &&
      other.brewedAt == brewedAt;

  @override
  int get hashCode => Object.hash(
    id,
    beanId,
    grinderId,
    method,
    grindTicks,
    recipe,
    shotTime,
    outcome,
    brewedAt,
  );

  @override
  String toString() =>
      'Brew($id, bean $beanId, grinder $grinderId @ $grindTicks, $recipe, '
      '${outcome?.name})';
}

/// What a new brew is saved with.
@immutable
class BrewDraft {
  const BrewDraft({
    required this.method,
    required this.recipe,
    required this.outcome,
    this.beanId,
    this.grinderId,
    this.grindTicks,
    this.shotTime,
  });

  final int? beanId;
  final int? grinderId;
  final BrewMethod method;
  final int? grindTicks;
  final BrewRecipe recipe;
  final Duration? shotTime;
  final BrewOutcome outcome;
}
