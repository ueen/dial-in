import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:meta/meta.dart';

/// A saved grinder setting for a bean × grinder × method. Saving again adds
/// a new entry, so the list doubles as history.
///
/// Every save is a try. A setting becomes [good] after **Finish** in Brew or
/// **Sweet spot** in Taste & Fix (CLAUDE.md §16.4); only good settings show
/// on the dial and teach suggestions for other beans. A sweet spot also
/// makes it [confirmed]: Finish alone may just mean "done", not "tasty".
@immutable
class GrindSetting {
  const GrindSetting({
    required this.id,
    required this.grinderId,
    required this.method,
    required this.ticks,
    required this.savedAt,
    this.beanId,
    this.good = false,
    this.planned = false,
    this.confirmed = false,
  });

  final int id;

  /// `null` when saved without a bean (allowed by the data model, even though
  /// the Grind screen currently always has one).
  final int? beanId;
  final int grinderId;
  final BrewMethod method;

  /// Position in ticks (`GrinderScale.ticksPerClick` per click).
  final int ticks;
  final DateTime savedAt;
  final bool good;

  /// Where Taste & Fix said to go next time. Wins over older good ones in
  /// the suggestion.
  final bool planned;

  /// Tasted as the sweet spot in Taste & Fix; counts double.
  final bool confirmed;

  GrindSetting copyWith({bool? good, bool? planned, bool? confirmed}) =>
      GrindSetting(
        id: id,
        beanId: beanId,
        grinderId: grinderId,
        method: method,
        ticks: ticks,
        savedAt: savedAt,
        good: good ?? this.good,
        planned: planned ?? this.planned,
        confirmed: confirmed ?? this.confirmed,
      );

  @override
  bool operator ==(Object other) =>
      other is GrindSetting &&
      other.id == id &&
      other.beanId == beanId &&
      other.grinderId == grinderId &&
      other.method == method &&
      other.ticks == ticks &&
      other.savedAt == savedAt &&
      other.good == good &&
      other.planned == planned &&
      other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(
    id,
    beanId,
    grinderId,
    method,
    ticks,
    savedAt,
    good,
    planned,
    confirmed,
  );

  @override
  String toString() =>
      'GrindSetting($id, bean $beanId, ${method.name}, $ticks'
      '${good ? ', good' : ''}${planned ? ', planned' : ''}'
      '${confirmed ? ', confirmed' : ''})';
}
