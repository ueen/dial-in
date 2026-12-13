import 'package:dial_in/app/state/selection.dart';
import 'package:dial_in/app/state/work_context_controller.dart';
import 'package:dial_in/data/providers.dart';
import 'package:dial_in/domain/brew/brew.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/taste/taste_round.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'taste_controller.g.dart';

/// What Taste & Fix works on (CLAUDE.md §16.5): the brew process handed
/// over by "Fix taste", or, without one, the current picks.
@immutable
class TasteContext {
  const TasteContext({
    required this.method,
    this.brew,
    this.beanId,
    this.grinder,
    this.ticks,
  });

  final BrewMethod method;
  final Brew? brew;
  final int? beanId;

  /// The grinder the cup was ground on; `null` when there is none.
  final Grinder? grinder;

  /// The grind that was tasted.
  final int? ticks;

  /// The espresso preset the brew was pulled as, if any.
  EspressoPreset? get preset {
    final brew = this.brew;
    final recipe = brew?.espresso;
    if (brew == null || recipe == null) return null;
    return EspressoPreset.of(recipe.ratioX10, shotTime: brew.shotTime);
  }

  /// A turbo shot gets its own fixes (ADR 0015).
  bool get turbo => preset == EspressoPreset.turbo;

  /// The fix for [taste] on this brew.
  TasteFix fixFor(Taste taste) => TasteFix.of(method, taste, turbo: turbo);

  /// The grind after [fix], in the grinder's step size; `null` when the fix
  /// leaves the grind alone or there is no grinder.
  int? grindAfter(TasteFix fix) {
    final grinder = this.grinder;
    final ticks = this.ticks;
    if (grinder == null || ticks == null) return null;
    return fix.grindAfter(
      grinder.scale,
      ticks,
      stepClicks: grinder.fixStepClicks,
    );
  }
}

/// The brew's grinder and grind, or the picked grinder at its position.
@riverpod
TasteContext tasteContext(Ref ref) {
  final brew = ref.watch(currentBrewProvider).value;
  if (brew != null) {
    final grinders = ref.watch(grindersProvider).value ?? const <Grinder>[];
    final grinder = grinders.where((g) => g.id == brew.grinderId).firstOrNull;
    return TasteContext(
      method: brew.method,
      brew: brew,
      beanId: brew.beanId,
      grinder: grinder,
      ticks: grinder == null ? null : brew.grindTicks ?? grinder.position,
    );
  }
  final grinder = ref.watch(selectedGrinderProvider);
  return TasteContext(
    method: ref.watch(workContextControllerProvider).method,
    beanId: ref.watch(selectedBeanProvider)?.id,
    grinder: grinder,
    ticks: grinder?.position,
  );
}

/// Taste & Fix rounds for a bean × method, newest first (the session's
/// history, §7); every bean's with [allBeans], every method's without a
/// [method].
@riverpod
Stream<List<TasteRound>> tasteHistory(
  Ref ref, {
  required int? beanId,
  required BrewMethod? method,
  bool allBeans = false,
}) => ref
    .watch(tasteRepositoryProvider)
    .watchHistory(
      beanId: beanId,
      method: method,
      allBeans: allBeans,
      limit: allBeans || method == null ? 40 : 20,
    );

/// The taste picked on the grid (or channeling); `null` until one is
/// tapped. A new brew process starts with nothing picked.
@riverpod
class TasteController extends _$TasteController {
  @override
  Taste? build() {
    ref.listen(
      workContextControllerProvider.select((w) => (w.brewId, w.method)),
      (_, _) => state = null,
    );
    return null;
  }

  /// Picks [taste]; picking it again clears it.
  void pick(Taste? taste) => state = taste == state ? null : taste;

  /// Logs the round under its brew and applies the fix for the picked
  /// taste:
  ///
  /// * a grind fix plans the new setting for this bean, so Grind suggests
  ///   it, and turns the grinder there with [setGrinder] ("Set & brew";
  ///   "Save" leaves the grinder alone). The tasted grind stops counting
  ///   as good unless a sweet spot confirmed it: Finish was too hopeful;
  /// * the sweet spot finishes the brew and confirms its grind for the
  ///   bean (§16.4), which then counts double;
  /// * yield, ratio and channeling fixes are advice only (§16.7).
  ///
  /// [fix] is the one the card shows: the cell's, or its dose alternative
  /// (advice only, the grind stays). The note for the next brew is saved by
  /// the screen on its own (§21.6).
  Future<TasteRound?> apply(
    TasteContext c, {
    TasteFix? fix,
    bool setGrinder = true,
  }) async {
    final taste = state!;
    final chosen = fix ?? c.fixFor(taste);
    final grinder = c.grinder;
    final to = c.grindAfter(chosen);
    // A fix is logged only under the brew it fixes: without one, the
    // advice and the planned grind still apply, but no round is kept.
    final brewId = c.brew?.id;
    final round = brewId == null
        ? null
        : await ref
              .read(tasteRepositoryProvider)
              .add(
                TasteRoundDraft(
                  brewId: brewId,
                  beanId: c.beanId,
                  grinderId: grinder?.id,
                  method: c.method,
                  taste: taste,
                  action: chosen.action,
                  fromTicks: c.ticks,
                  toTicks: to,
                ),
              );
    if (grinder != null && to != null) {
      final from = c.ticks;
      if (from != null && from != to) {
        await ref
            .read(grindSettingRepositoryProvider)
            .doubt(
              beanId: c.beanId,
              grinderId: grinder.id,
              method: c.method,
              ticks: from,
            );
      }
      await ref
          .read(grindSettingRepositoryProvider)
          .plan(
            beanId: c.beanId,
            grinderId: grinder.id,
            method: c.method,
            ticks: to,
          );
      if (setGrinder) {
        await ref.read(grinderRepositoryProvider).setPosition(grinder.id, to);
      }
    }
    if (chosen.action == FixAction.sweetSpot) {
      final brew = c.brew;
      if (brew != null) {
        await ref
            .read(brewRepositoryProvider)
            .setOutcome(brew.id, BrewOutcome.finished);
      }
      final ticks = c.ticks;
      // A grind belongs to beans, as in Brew.
      if (c.beanId != null && grinder != null && ticks != null) {
        await ref
            .read(grindSettingRepositoryProvider)
            .confirm(
              beanId: c.beanId,
              grinderId: grinder.id,
              method: c.method,
              ticks: ticks,
            );
      }
    }
    if (ref.mounted) state = null;
    return round;
  }
}
