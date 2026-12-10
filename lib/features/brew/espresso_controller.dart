import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_draft.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/shot_timer.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'espresso_controller.g.dart';

/// The espresso being prepared for a bean (`null` = without beans). Kept
/// alive, so the recipe and a running shot timer survive leaving Brew.
///
/// Starts from the bean's last espresso, or the roast band's defaults
/// (CLAUDE.md §6.1), until the user edits it.
@Riverpod(keepAlive: true)
class EspressoController extends _$EspressoController {
  DateTime Function() get _now => ref.read(clockProvider);

  @override
  EspressoDraft build(int? beanId) {
    final latest = latestBrewProvider(
      beanId: beanId,
      method: BrewMethod.espresso,
    );
    ref.listen(latest, (_, next) {
      final recipe = next.value?.espresso;
      if (recipe != null && !state.edited && state.timer.isIdle) {
        state = EspressoDraft(recipe: recipe, link: state.link);
      }
    });
    final last = ref.read(latest).value?.espresso;
    if (last != null) return EspressoDraft(recipe: last);
    final beans = ref.read(beansProvider).value ?? const <Bean>[];
    final roast = beans.where((b) => b.id == beanId).firstOrNull?.roastLevel;
    return EspressoDraft(recipe: RoastDefaults.of(roast?.band).recipe);
  }

  /// A recipe from the brew history: it replaces the draft as if typed.
  void load(EspressoRecipe recipe) =>
      state = EspressoDraft(recipe: recipe, link: state.link, edited: true);

  void setDose(int doseDg) => state = state.withDose(doseDg);

  void setRatio(int ratioX10) => state = state.withRatio(ratioX10);

  void setYield(int yieldDg) => state = state.withYield(yieldDg);

  void preset(EspressoPreset preset) => state = state.withPreset(preset);

  void link(ChainLink link) => state = state.withLink(link);

  void startTimer() => state = state.withTimer(state.timer.start(_now()));

  void stopTimer() => state = state.withTimer(state.timer.stop(_now()));

  void resetTimer() => state = state.withTimer(ShotTimer.idle);

  /// A time from the user's own timer, in tenths of a second (0 clears it).
  void typeTime(int tenths) => state = state.withTimer(
    ShotTimer(banked: Duration(milliseconds: tenths.clamp(0, 6000) * 100)),
  );

  /// Saves the brew with the grinder's current position (CLAUDE.md §16.5).
  ///
  /// [BrewOutcome.finished] marks the grind good for this bean, so it
  /// counts on the wheel. [BrewOutcome.tasting] hands the brew to Taste &
  /// Fix. Either way it becomes the current brew process.
  Future<Brew> save(BrewOutcome outcome, {Grinder? grinder}) async {
    final draft = state;
    final now = _now();
    // The panel writes the dial a moment after it stops: read it fresh.
    final g = grinder == null
        ? null
        : await ref.read(grinderRepositoryProvider).byId(grinder.id);
    final brew = await ref
        .read(brewRepositoryProvider)
        .add(
          BrewDraft(
            beanId: beanId,
            grinderId: g?.id,
            grindTicks: g?.position,
            method: BrewMethod.espresso,
            recipe: draft.recipe,
            shotTime: draft.timer.measured(now),
            outcome: outcome,
          ),
        );
    if (g != null) {
      // Finish: the grind is good. Fix taste: it is a try (Grind itself
      // no longer saves).
      final settings = ref.read(grindSettingRepositoryProvider);
      final record = outcome == BrewOutcome.finished
          ? settings.markGood
          : settings.logTry;
      await record(
        beanId: beanId,
        grinderId: g.id,
        method: BrewMethod.espresso,
        ticks: g.position,
      );
    }
    // The brew stays the current process after Finish too, so Taste & Fix
    // can still look at it; only its clear button or the next brew
    // replaces it.
    ref.read(workContextControllerProvider.notifier).selectBrew(brew.id);
    state = EspressoDraft(recipe: draft.recipe, link: draft.link);
    return brew;
  }
}

/// The time source, replaceable in tests.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;
