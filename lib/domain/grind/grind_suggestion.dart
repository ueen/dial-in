import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// Where a suggested setting comes from, in order of preference.
enum SuggestionSource {
  /// The last setting saved for this bean × grinder × method.
  lastSaved,

  /// The grinder's espresso/filter calibration point, adjusted for roast.
  grinderHint,

  /// No data at all: a typical point in the grinder's range.
  rangeGuess,
}

@immutable
class GrindSuggestion {
  const GrindSuggestion(this.clicks, this.source);

  final int clicks;
  final SuggestionSource source;

  @override
  bool operator ==(Object other) =>
      other is GrindSuggestion &&
      other.clicks == clicks &&
      other.source == source;

  @override
  int get hashCode => Object.hash(clicks, source);

  @override
  String toString() => 'GrindSuggestion($clicks, ${source.name})';
}

/// Suggests a grinder setting (CLAUDE.md §5.2). It is only ever shown as a
/// suggestion; the UI never applies it silently.
///
/// Roast adjustment: lighter roasts grind finer (fewer clicks), darker ones
/// coarser, by [roastOffset] clicks per stop away from medium.
GrindSuggestion suggestGrind({
  required Grinder grinder,
  required BrewMethod method,
  RoastLevel? roast,
  int? lastSavedClicks,
}) {
  final scale = grinder.scale;
  if (lastSavedClicks != null) {
    return GrindSuggestion(
      scale.clamp(lastSavedClicks),
      SuggestionSource.lastSaved,
    );
  }
  final offset = roast == null ? 0 : roastOffset(grinder, roast);
  final hint = grinder.hintFor(method);
  if (hint != null) {
    return GrindSuggestion(
      scale.clamp(hint + offset),
      SuggestionSource.grinderHint,
    );
  }
  // Espresso sits low in the range, filter around the middle.
  final share = switch (method) {
    BrewMethod.espresso => 0.25,
    BrewMethod.filter => 0.6,
  };
  final span = scale.maxClicks + 1;
  return GrindSuggestion(
    scale.clamp((span * share).round() + offset),
    SuggestionSource.rangeGuess,
  );
}

/// Clicks to add for [roast] relative to a medium roast: negative (finer)
/// for lighter roasts. One roast stop is about a third of a number.
int roastOffset(Grinder grinder, RoastLevel roast) {
  final perStop = (grinder.scale.stepsPerNumber / 3).round();
  return (roast.index - RoastLevel.medium.index) * (perStop < 1 ? 1 : perStop);
}
