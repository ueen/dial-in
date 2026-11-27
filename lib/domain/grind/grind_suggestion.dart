import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// Where a suggested setting comes from, in order of preference.
enum SuggestionSource {
  /// The last setting saved for this bean on this grinder × method.
  thisBean,

  /// Settings saved for other beans on this grinder × method, adjusted for
  /// the roast difference.
  otherBeans,
}

@immutable
class GrindSuggestion {
  const GrindSuggestion(this.clicks, this.source, {this.basedOn = 1});

  final int clicks;
  final SuggestionSource source;

  /// How many beans the suggestion is based on.
  final int basedOn;

  @override
  bool operator ==(Object other) =>
      other is GrindSuggestion &&
      other.clicks == clicks &&
      other.source == source &&
      other.basedOn == basedOn;

  @override
  int get hashCode => Object.hash(clicks, source, basedOn);

  @override
  String toString() => 'GrindSuggestion($clicks, ${source.name}, $basedOn)';
}

/// Suggests a setting purely from what was saved in practice (owner
/// decision: no calibration hints, no range guess). It is only ever shown
/// as a suggestion; the UI never applies it silently.
///
/// [history] holds the settings saved on one grinder × method, newest
/// first, for any bean. [roastOf] looks up a bean's roast level.
/// Returns `null` until something was saved on this grinder × method.
///
/// 1. The newest setting for [beanId] wins.
/// 2. Otherwise the newest setting of every other bean, shifted by the
///    roast difference ([roastOffset]), and the median of those.
GrindSuggestion? suggestGrind({
  required GrinderScale scale,
  required List<GrindSetting> history,
  required int? beanId,
  RoastLevel? roast,
  RoastLevel? Function(int? beanId)? roastOf,
}) {
  if (history.isEmpty) return null;
  for (final s in history) {
    if (s.beanId == beanId) {
      return GrindSuggestion(scale.clamp(s.clicks), SuggestionSource.thisBean);
    }
  }
  final latestPerBean = <int?, GrindSetting>{};
  for (final s in history) {
    latestPerBean.putIfAbsent(s.beanId, () => s);
  }
  final adjusted = [
    for (final s in latestPerBean.values)
      s.clicks + _shift(scale, roastOf?.call(s.beanId), roast),
  ]..sort();
  final mid = adjusted.length ~/ 2;
  final median = adjusted.length.isOdd
      ? adjusted[mid]
      : ((adjusted[mid - 1] + adjusted[mid]) / 2).round();
  return GrindSuggestion(
    scale.clamp(median),
    SuggestionSource.otherBeans,
    basedOn: adjusted.length,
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
