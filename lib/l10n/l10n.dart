import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/brew_recipe.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/brew/filter_recipe.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

export 'package:dial_in/l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Labels for domain enums live here, so the domain stays free of Flutter.
extension WorkflowL10n on AppLocalizations {
  String workflowTitle(Workflow w) => switch (w) {
    Workflow.beans => workflowBeans,
    Workflow.grind => workflowGrind,
    Workflow.brew => workflowBrew,
    Workflow.taste => workflowTaste,
  };

  String workflowHint(Workflow w) => switch (w) {
    Workflow.beans => workflowBeansHint,
    Workflow.grind => workflowGrindHint,
    Workflow.brew => workflowBrewHint,
    Workflow.taste => workflowTasteHint,
  };

  String roastName(RoastLevel r) => switch (r) {
    RoastLevel.extremelyLight => roastExtremelyLight,
    RoastLevel.light => roastLight,
    RoastLevel.mediumLight => roastMediumLight,
    RoastLevel.medium => roastMedium,
    RoastLevel.mediumDark => roastMediumDark,
    RoastLevel.dark => roastDark,
    RoastLevel.extremelyDark => roastExtremelyDark,
  };

  String methodName(BrewMethod m) => switch (m) {
    BrewMethod.espresso => methodEspresso,
    BrewMethod.filter => methodFilter,
  };

  /// The bean's title, or "Bean #3" when it has none.
  String beanName(Bean bean) =>
      bean.hasTitle ? bean.title!.trim() : beanUntitled(bean.id);

  /// A setting in the grinder's own notation.
  String grind(GrinderScale scale, int ticks) => scale.formatTicks(ticks);

  String presetName(EspressoPreset p) => switch (p) {
    EspressoPreset.ristretto => brewPresetRistretto,
    EspressoPreset.normale => brewPresetNormale,
    EspressoPreset.lungo => brewPresetLungo,
    EspressoPreset.turbo => brewPresetTurbo,
  };

  /// A value stored in tenths, in this language: `16`, `17,5`.
  String tenths(int value) =>
      NumberFormat('0.#', localeName).format(value / 10);

  /// `16 g → 32 g · 1:2`.
  String recipeSummary(BrewRecipe r) => brewSummary(
    tenths(r.doseDg),
    tenths(r.yieldDg),
    tenths(r.ratioX10),
  );

  /// `92–94`.
  String range(IntRange r) => r.min == r.max ? '${r.min}' : '${r.min}–${r.max}';

  String extractionName(Extraction e) => switch (e) {
    Extraction.sour => tasteSour,
    Extraction.balanced => tasteBalanced,
    Extraction.bitter => tasteBitter,
  };

  /// The body / concentration rows, in the cheat sheet's words for both
  /// methods (CLAUDE.md §7).
  String bodyName(Strength s) => switch (s) {
    Strength.strong => tasteThick,
    Strength.medium => tasteSilky,
    Strength.weak => tasteWatery,
  };

  /// What a cell of the grid feels like ("Sweet, round, long finish").
  String tasteFeel(BrewMethod m, CupTaste t) => switch ((
    m,
    t.extraction,
    t.strength,
  )) {
    (BrewMethod.espresso, Extraction.sour, Strength.strong) =>
      tasteEspressoSourThick,
    (BrewMethod.espresso, Extraction.balanced, Strength.strong) =>
      tasteEspressoBalancedThick,
    (BrewMethod.espresso, Extraction.bitter, Strength.strong) =>
      tasteEspressoBitterThick,
    (BrewMethod.espresso, Extraction.sour, Strength.medium) =>
      tasteEspressoSourSilky,
    (BrewMethod.espresso, Extraction.balanced, Strength.medium) =>
      tasteEspressoBalancedSilky,
    (BrewMethod.espresso, Extraction.bitter, Strength.medium) =>
      tasteEspressoBitterSilky,
    (BrewMethod.espresso, Extraction.sour, Strength.weak) =>
      tasteEspressoSourWatery,
    (BrewMethod.espresso, Extraction.balanced, Strength.weak) =>
      tasteEspressoBalancedWatery,
    (BrewMethod.espresso, Extraction.bitter, Strength.weak) =>
      tasteEspressoBitterWatery,
    (BrewMethod.filter, Extraction.sour, Strength.strong) =>
      tasteFilterSourStrong,
    (BrewMethod.filter, Extraction.balanced, Strength.strong) =>
      tasteFilterBalancedStrong,
    (BrewMethod.filter, Extraction.bitter, Strength.strong) =>
      tasteFilterBitterStrong,
    (BrewMethod.filter, Extraction.sour, Strength.medium) =>
      tasteFilterSourMedium,
    (BrewMethod.filter, Extraction.balanced, Strength.medium) =>
      tasteFilterBalancedMedium,
    (BrewMethod.filter, Extraction.bitter, Strength.medium) =>
      tasteFilterBitterMedium,
    (BrewMethod.filter, Extraction.sour, Strength.weak) => tasteFilterSourWeak,
    (BrewMethod.filter, Extraction.balanced, Strength.weak) =>
      tasteFilterBalancedWeak,
    (BrewMethod.filter, Extraction.bitter, Strength.weak) =>
      tasteFilterBitterWeak,
  };

  /// "Sour · watery", or "Sour and bitter at once?".
  String tasteName(BrewMethod m, Taste t) => switch (t) {
    Channeling() => tasteChanneling,
    CupTaste(:final extraction, :final strength) => tasteRoundTaste(
      extractionName(extraction),
      bodyName(strength),
    ),
  };

  String fixActionName(FixAction a) => switch (a) {
    FixAction.grindFiner => tasteActionFiner,
    FixAction.grindCoarser => tasteActionCoarser,
    FixAction.longerYield => tasteActionLongerYield,
    FixAction.shorterYield => tasteActionShorterYield,
    FixAction.moreWater => tasteActionMoreWater,
    FixAction.lessWater => tasteActionLessWater,
    FixAction.sweetSpot => tasteActionSweetSpot,
    FixAction.puckPrep => tasteActionPuckPrep,
    FixAction.evenBed => tasteActionEvenBed,
  };

  /// What to do for an advice-only fix; empty for a grind fix, whose
  /// advice is the new setting.
  String fixAdvice(FixAction a) => switch (a) {
    FixAction.longerYield => tasteLongerYieldBody,
    FixAction.shorterYield => tasteShorterYieldBody,
    FixAction.moreWater => tasteMoreWaterBody,
    FixAction.lessWater => tasteLessWaterBody,
    FixAction.sweetSpot => tasteSweetSpotBody,
    FixAction.puckPrep => tastePuckPrepBody,
    FixAction.evenBed => tasteEvenBedBody,
    FixAction.grindFiner || FixAction.grindCoarser => '',
  };

  String fixTip(FixTip t) => switch (t) {
    FixTip.hotterWater => tasteTipHotterWater,
    FixTip.coolerWater => tasteTipCoolerWater,
    FixTip.alsoWeaker => tasteTipAlsoWeaker,
    FixTip.alsoStronger => tasteTipAlsoStronger,
  };

  String dripperName(Dripper d) => switch (d) {
    Dripper.v60 => dripperV60,
    Dripper.kalita => dripperKalita,
    Dripper.chemex => dripperChemex,
    Dripper.origami => dripperOrigami,
    Dripper.aeroPress => dripperAeroPress,
    Dripper.switchValve => dripperSwitch,
    Dripper.other => dripperOther,
  };

  /// The recipe's name, or its dripper's when it has none.
  String filterRecipeName(FilterRecipe r) =>
      r.name.trim().isEmpty ? dripperName(r.dripper) : r.name.trim();

  /// `15 g · 250 g water · 95 °C`.
  String filterRecipeSummary(FilterRecipe r) =>
      filterRecipeDetail(tenths(r.doseDg), r.waterG, r.tempC);

  /// What a kind of step is called in the step editor.
  String pourKindName(PourKind k) => switch (k) {
    PourKind.bloom => filterStepBloom,
    PourKind.pour => filterKindPour,
    PourKind.stir => filterStepStir,
    PourKind.swirl => filterStepSwirl,
    PourKind.release => filterStepRelease,
    PourKind.press => filterStepPress,
  };

  /// What step [index] of [recipe] is called in the guide: plain pours
  /// are numbered ("Pulse 2"), the rest go by their kind.
  String pourName(FilterRecipe recipe, int index) {
    final kind = recipe.pours[index].kind;
    if (kind != PourKind.pour) return pourKindName(kind);
    final n = recipe.pours
        .take(index + 1)
        .where((p) => p.kind == PourKind.pour)
        .length;
    return filterStepPulse(n);
  }
}
