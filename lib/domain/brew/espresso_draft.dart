import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:meta/meta.dart';

/// The espresso being prepared in Brew: the recipe, which link of the
/// chain is active, and the shot timer.
@immutable
class EspressoDraft {
  const EspressoDraft({
    required this.recipe,
    this.link = ChainLink.inRatio,
    this.timer = ShotTimer.idle,
    this.edited = false,
  });

  final EspressoRecipe recipe;
  final ChainLink link;
  final ShotTimer timer;

  /// The user changed the recipe; a loaded recipe no longer replaces it.
  final bool edited;

  /// The preset whose ratio this recipe has, if any.
  EspressoPreset? get preset => EspressoPreset.values
      .where((p) => p.ratioX10 == recipe.ratioX10)
      .firstOrNull;

  EspressoDraft withDose(int doseDg) => _edit(recipe.withDose(doseDg, link));

  EspressoDraft withRatio(int ratioX10) =>
      _edit(recipe.withRatio(ratioX10, link));

  EspressoDraft withYield(int yieldDg) =>
      _edit(recipe.withYield(yieldDg, link));

  EspressoDraft withPreset(EspressoPreset preset) => withRatio(preset.ratioX10);

  EspressoDraft withLink(ChainLink link) =>
      EspressoDraft(recipe: recipe, link: link, timer: timer, edited: edited);

  EspressoDraft withTimer(ShotTimer timer) =>
      EspressoDraft(recipe: recipe, link: link, timer: timer, edited: edited);

  EspressoDraft _edit(EspressoRecipe next) =>
      EspressoDraft(recipe: next, link: link, timer: timer, edited: true);

  @override
  bool operator ==(Object other) =>
      other is EspressoDraft &&
      other.recipe == recipe &&
      other.link == link &&
      other.timer == timer &&
      other.edited == edited;

  @override
  int get hashCode => Object.hash(recipe, link, timer, edited);
}
