/// The four workflows on the home grid. They flow into each other as one
/// dialing-in loop: Beans → Grind → Brew → Taste → back to Grind.
enum Workflow {
  beans,
  grind,
  brew,
  taste
  ;

  /// Where the big "Next →" button leads.
  Workflow get next => switch (this) {
    Workflow.beans => Workflow.grind,
    Workflow.grind => Workflow.brew,
    Workflow.brew => Workflow.taste,
    // A taste fix usually changes the grind, so the loop closes there.
    Workflow.taste => Workflow.grind,
  };

  /// 1-based number shown on the home tile.
  int get number => index + 1;
}
