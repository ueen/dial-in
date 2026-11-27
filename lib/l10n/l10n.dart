import 'package:dial_in/domain/roast_level.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:dial_in/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';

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
}
