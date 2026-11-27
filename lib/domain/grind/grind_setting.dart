import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:meta/meta.dart';

/// A saved grinder setting for a bean × grinder × method. Saving again adds
/// a new entry, so the list doubles as history.
@immutable
class GrindSetting {
  const GrindSetting({
    required this.id,
    required this.grinderId,
    required this.method,
    required this.clicks,
    required this.savedAt,
    this.beanId,
  });

  final int id;

  /// `null` when saved without a bean (allowed by the data model, even though
  /// the Grind screen currently always has one).
  final int? beanId;
  final int grinderId;
  final BrewMethod method;
  final int clicks;
  final DateTime savedAt;

  @override
  bool operator ==(Object other) =>
      other is GrindSetting &&
      other.id == id &&
      other.beanId == beanId &&
      other.grinderId == grinderId &&
      other.method == method &&
      other.clicks == clicks &&
      other.savedAt == savedAt;

  @override
  int get hashCode =>
      Object.hash(id, beanId, grinderId, method, clicks, savedAt);
}
