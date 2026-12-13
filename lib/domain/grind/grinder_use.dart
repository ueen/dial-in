import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grind_setting.dart';

/// What a grinder is mostly used for, from its saved settings.
enum GrinderUse { espresso, filter, both }

/// How many of the newest settings count, so a grinder that changed jobs
/// soon says so.
const _recent = 40;

/// The method behind at least this share of the recent settings is what
/// the grinder is mostly used for; below it, it is used for both.
const _mostly = 0.75;

/// What a grinder is mostly used for, from its [settings] (newest first),
/// or `null` before it has any.
GrinderUse? grinderUse(Iterable<GrindSetting> settings) {
  final recent = settings.take(_recent).toList();
  if (recent.isEmpty) return null;
  final espresso =
      recent.where((s) => s.method == BrewMethod.espresso).length /
      recent.length;
  if (espresso >= _mostly) return GrinderUse.espresso;
  if (1 - espresso >= _mostly) return GrinderUse.filter;
  return GrinderUse.both;
}
