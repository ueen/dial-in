import 'package:dial_in/domain/grind/grind_setting.dart';
import 'package:dial_in/domain/grind/grind_suggestion.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:dial_in/domain/roast_level.dart';

/// The ids of the good grinds in [settings] (one grinder × method) that sit
/// far off the rest, like a setting saved by accident. The dial leaves them
/// out of its range arc and fades their dots.
///
/// Each grind is first moved to a medium roast ([roastOffset]), so a
/// light and a dark bean are not outliers just for their roast. Then it is
/// an outlier when it lies more than three robust standard deviations
/// (1.4826 × the median absolute deviation) from the median, and at least
/// a number (two clicks or more) away. With fewer than [minCount] grinds
/// there is too little to tell, and nothing is left out.
Set<int> grindOutliers({
  required GrinderScale scale,
  required Iterable<GrindSetting> settings,
  RoastLevel? Function(int? beanId)? roastOf,
  int minCount = 5,
}) {
  final good = settings.where((s) => s.good).toList();
  if (good.length < minCount) return const {};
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
  final mid = _median(value.values);
  final mad = _median([for (final v in value.values) (v - mid).abs()]);
  final floor = GrinderScale.ticksOf(
    scale.stepsPerNumber < 2 ? 2 : scale.stepsPerNumber,
  );
  final limit = 3 * 1.4826 * mad;
  return {
    for (final MapEntry(:key, value: v) in value.entries)
      if ((v - mid).abs() > (limit < floor ? floor : limit)) key,
  };
}

double _median(Iterable<num> values) {
  final sorted = values.toList()..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid].toDouble()
      : (sorted[mid - 1] + sorted[mid]) / 2;
}
