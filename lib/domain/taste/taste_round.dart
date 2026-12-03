import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/taste/taste.dart';
import 'package:dial_in/domain/taste/taste_fix.dart';
import 'package:meta/meta.dart';

/// One round of Taste & Fix: what the cup tasted like and what was done
/// about it (CLAUDE.md §7). The rounds for a bean × method are the
/// session's history ("sour/thin → finer → sweet spot ✓").
@immutable
class TasteRound {
  const TasteRound({
    required this.id,
    required this.method,
    required this.taste,
    required this.action,
    required this.tastedAt,
    this.brewId,
    this.beanId,
    this.grinderId,
    this.fromTicks,
    this.toTicks,
  });

  final int id;

  /// The brew that was tasted; `null` when tasted without one.
  final int? brewId;
  final int? beanId;
  final int? grinderId;
  final BrewMethod method;
  final Taste taste;
  final FixAction action;

  /// The grind that was tasted and, for a grind fix, the one applied.
  final int? fromTicks;
  final int? toTicks;
  final DateTime tastedAt;

  @override
  bool operator ==(Object other) =>
      other is TasteRound &&
      other.id == id &&
      other.brewId == brewId &&
      other.beanId == beanId &&
      other.grinderId == grinderId &&
      other.method == method &&
      other.taste == taste &&
      other.action == action &&
      other.fromTicks == fromTicks &&
      other.toTicks == toTicks &&
      other.tastedAt == tastedAt;

  @override
  int get hashCode => Object.hash(
    id,
    brewId,
    beanId,
    grinderId,
    method,
    taste,
    action,
    fromTicks,
    toTicks,
    tastedAt,
  );

  @override
  String toString() =>
      'TasteRound($id, ${taste.code} → ${action.name}, $fromTicks → $toTicks)';
}

/// What a new round is saved with.
@immutable
class TasteRoundDraft {
  const TasteRoundDraft({
    required this.method,
    required this.taste,
    required this.action,
    this.brewId,
    this.beanId,
    this.grinderId,
    this.fromTicks,
    this.toTicks,
  });

  final int? brewId;
  final int? beanId;
  final int? grinderId;
  final BrewMethod method;
  final Taste taste;
  final FixAction action;
  final int? fromTicks;
  final int? toTicks;
}
