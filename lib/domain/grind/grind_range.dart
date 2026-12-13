import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';

/// How the dial shows the good grinds of one grinder × method: the ids it
/// fades (a pale dot, left out of the range arc) and the ones it hides.
typedef GrindSpread = ({Set<int> faded, Set<int> hidden});

/// The most good grinds the range looks at (enough dots to show a range
/// without turning the dial into noise); older ones are hidden.
const maxRangeGrinds = 40;

/// The good grinds in [settings] that make the range, newest first: recent
/// and not strays ([grindSpread]). The dial draws its arc around them and
/// the grind suggestion takes its median from them, so the two agree.
List<GrindSetting> rangeGrinds({
  required GrinderScale scale,
  required Iterable<GrindSetting> settings,
  required DateTime now,
  RoastLevel? Function(int? beanId)? roastOf,
}) {
  final spread = grindSpread(
    scale: scale,
    settings: settings,
    now: now,
    roastOf: roastOf,
  );
  return _newestGood(settings)
      .where(
        (s) => !spread.faded.contains(s.id) && !spread.hidden.contains(s.id),
      )
      .toList();
}

/// Sorts the good grinds in [settings] (one grinder × method) for the dial,
/// with a bias to recent ones (ADR 0016). Only the newest [maxRangeGrinds]
/// are looked at; older ones are hidden.
///
/// **Recent** are the newest [recentCount] good grinds, however long ago,
/// plus every one from the last [recentDays]: someone who brews once a
/// week keeps their range, someone who brews daily sees it follow them.
/// Only recent grinds make the range; older ones fade.
///
/// **Strays** sit far off the recent ones, like a setting saved by
/// accident. Each grind is first moved to a medium roast ([roastOffset]),
/// so a light and a dark bean are not strays for their roast. Then it is a
/// stray when it lies more than three robust standard deviations (1.4826 ×
/// the median absolute deviation) from the recent median, and at least a
/// number (two clicks or more) away. A recent stray fades, an old one is
/// hidden. With fewer than [minCount] good grinds there is too little to
/// tell, and nothing is a stray.
GrindSpread grindSpread({
  required GrinderScale scale,
  required Iterable<GrindSetting> settings,
  required DateTime now,
  RoastLevel? Function(int? beanId)? roastOf,
  int minCount = 5,
  int recentCount = 10,
  int recentDays = 60,
}) {
  final all = _newestGood(settings);
  final good = all.take(maxRangeGrinds).toList();
  final gone = {for (final s in all.skip(maxRangeGrinds)) s.id};
  final since = now.subtract(Duration(days: recentDays));
  final old = {
    for (final (i, s) in good.indexed)
      if (i >= recentCount && s.savedAt.isBefore(since)) s.id,
  };
  if (good.length < minCount) return (faded: old, hidden: gone);
  final value = {
    for (final s in good)
      s.id:
          s.ticks +
          switch (roastOf?.call(s.beanId)) {
            null => 0,
            final roast => GrinderScale.ticksOf(
              roastOffset(scale, roast, RoastLevel.medium),
            ),
          },
  };
  final recent = [
    for (final s in good)
      if (!old.contains(s.id)) value[s.id]!,
  ];
  final mid = _median(recent);
  final mad = _median([for (final v in recent) (v - mid).abs()]);
  final floor = GrinderScale.ticksOf(
    scale.stepsPerNumber < 2 ? 2 : scale.stepsPerNumber,
  );
  final limit = 3 * 1.4826 * mad;
  final strays = {
    for (final MapEntry(:key, value: v) in value.entries)
      if ((v - mid).abs() > (limit < floor ? floor : limit)) key,
  };
  final hidden = old.intersection(strays);
  return (
    faded: {...old, ...strays}.difference(hidden),
    hidden: {...hidden, ...gone},
  );
}

List<GrindSetting> _newestGood(Iterable<GrindSetting> settings) =>
    settings.where((s) => s.good).toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

double _median(Iterable<num> values) {
  final sorted = values.toList()..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid].toDouble()
      : (sorted[mid - 1] + sorted[mid]) / 2;
}
