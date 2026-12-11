import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/widgets/comic_icons.dart';
import 'package:dial_in/domain/workflow.dart';
import 'package:flutter/painting.dart';

/// Visual identity of each workflow (tile colour, icon). Brew wears the
/// taste grid's sweet-spot orange.
extension WorkflowStyle on Workflow {
  Color get color => switch (this) {
    Workflow.beans => DialInColors.sand,
    Workflow.grind => DialInColors.yellow,
    Workflow.brew => DialInColors.orange,
    Workflow.taste => DialInColors.lime,
  };

  /// Taste & Fix fades from sour (left) to bitter (right), like its grid.
  Color? get fadeTo => switch (this) {
    Workflow.taste => DialInColors.bitter,
    _ => null,
  };

  ComicIconKind get icon => switch (this) {
    Workflow.beans => ComicIconKind.bean,
    Workflow.grind => ComicIconKind.dial,
    Workflow.brew => ComicIconKind.cup,
    Workflow.taste => ComicIconKind.tasteGrid,
  };

  /// Build phase (see CLAUDE.md §9) in which the real screen lands.
  int get phase => switch (this) {
    Workflow.beans => 3,
    Workflow.grind => 2,
    Workflow.brew => 4,
    Workflow.taste => 5,
  };
}
