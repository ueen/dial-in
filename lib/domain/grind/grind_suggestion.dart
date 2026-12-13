import 'package:dial_in/domain/grind/grind_range.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// Where a suggested setting comes from, in order of preference.
enum SuggestionSource {
  /// A setting saved for this bean on this grinder × method: the newest
  /// good or planned one, else the newest try.
  thisBean,

  /// Good settings of other beans on this grinder × method, adjusted for
  /// the roast difference.
  otherBeans,
}

@immutable
class GrindSuggestion {
  const GrindSuggestion(this.ticks, this.source, {this.basedOn = 1});

  /// Position in ticks.
  final int ticks;
  final SuggestionSource source;

  /// How many beans the suggestion is based on.
  final int basedOn;

  @override
  bool operator ==(Object other) =>
      other is GrindSuggestion &&
      other.ticks == ticks &&
      other.source == source &&
      other.basedOn == basedOn;

  @override
  int get hashCode => Object.hash(ticks, source, basedOn);

  @override
  String toString() => 'GrindSuggestion($ticks, ${source.name}, $basedOn)';
}

/// Suggests a setting purely from what was saved in practice (owner
/// decision: no calibration hints, no range guess). It is only ever shown
/// as a suggestion; the UI never applies it silently.
///
/// [history] holds the settings saved on one grinder × method, newest
/// first, for any bean. [roastOf] looks up a bean's roast level.
/// Returns `null` until something usable was saved.
///
/// 1. This bean: its newest good or planned setting (a taste fix says
///    where to go next), else its newest try (you pick up where you left
///    off while dialing in).
///    It is kept as saved, between clicks too on a continuous dial.
/// 2. Otherwise the newest *good* setting of every other bean among the
///    grinds that make the dial's range ([rangeGrinds]: recent, no strays,
///    ADR 0016), shifted by the roast difference ([roastOffset]), and the
///    median of those, on a whole click (a guess, not a reading). A
///    confirmed one (a tasted sweet spot) counts twice; a plain Finish may
///    not have been tasty.
GrindSuggestion? suggestGrind({
  required GrinderScale scale,
  required List<GrindSetting> history,
  required int? beanId,
  required DateTime now,
  RoastLevel? roast,
  RoastLevel? Function(int? beanId)? roastOf,
}) {
  final own = history.where((s) => s.beanId == beanId);
  final mine =
      own.where((s) => s.good || s.planned).firstOrNull ?? own.firstOrNull;
  if (mine != null) {
    // Exactly where it was saved, between clicks too (`2.1·`): a pinned
    // sub-click is the point of a continuous dial.
    return GrindSuggestion(scale.snap(mine.ticks), SuggestionSource.thisBean);
  }
  final latestPerBean = <int?, GrindSetting>{};
  for (final s in rangeGrinds(
    scale: scale,
    settings: history,
    now: now,
    roastOf: roastOf,
  )) {
    latestPerBean.putIfAbsent(s.beanId, () => s);
  }
  if (latestPerBean.isEmpty) return null;
  final adjusted = [
    for (final s in latestPerBean.values)
      for (var i = 0; i < (s.confirmed ? 2 : 1); i++)
        s.ticks +
            GrinderScale.ticksOf(
              _shift(scale, roastOf?.call(s.beanId), roast),
            ),
  ]..sort();
  final mid = adjusted.length ~/ 2;
  final median = adjusted.length.isOdd
      ? adjusted[mid]
      : ((adjusted[mid - 1] + adjusted[mid]) / 2).round();
  return GrindSuggestion(
    scale.toClick(median),
    SuggestionSource.otherBeans,
    basedOn: latestPerBean.length,
  );
}

int _shift(GrinderScale scale, RoastLevel? from, RoastLevel? to) =>
    from == null || to == null ? 0 : roastOffset(scale, from, to);

/// Clicks to move when going from a [from] roast to a [to] roast: finer
/// towards lighter roasts, in whichever direction the grinder grinds finer.
/// One roast stop is about a third of a number, at least one click.
int roastOffset(GrinderScale scale, RoastLevel from, RoastLevel to) {
  final perStop = (scale.stepsPerNumber / 3).round();
  final lighter = from.index - to.index;
  return lighter * (perStop < 1 ? 1 : perStop) * scale.finerSign;
}
