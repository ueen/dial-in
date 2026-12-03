import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/brew/espresso_recipe.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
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
  String recipeSummary(EspressoRecipe r) => brewSummary(
    tenths(r.doseDg),
    tenths(r.yieldDg),
    tenths(r.ratioX10),
  );

  /// `92–94`.
  String range(IntRange r) => r.min == r.max ? '${r.min}' : '${r.min}–${r.max}';
}
