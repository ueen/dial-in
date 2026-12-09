import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:meta/meta.dart';

/// What the user is currently working with, shared by all workflows: the
/// bean (optional except in Grind), the grinder, the brew method and the
/// brew process waiting in Taste & Fix.
@immutable
class WorkContext {
  const WorkContext({
    this.beanId,
    this.grinderId,
    this.method = BrewMethod.espresso,
    this.brewId,
  });

  factory WorkContext.fromJson(Map<String, Object?> json) => WorkContext(
    beanId: json['beanId'] as int?,
    grinderId: json['grinderId'] as int?,
    method:
        BrewMethod.values.asNameMap()[json['method']] ?? BrewMethod.espresso,
  );

  /// `null` = working without a bean.
  final int? beanId;
  final int? grinderId;
  final BrewMethod method;

  /// The last brew (after Finish or Fix taste), shown in Taste & Fix;
  /// cleared with the clear button there. It lasts for this app session
  /// only: it is not persisted, so a restart starts Taste & Fix empty.
  final int? brewId;

  Map<String, Object?> toJson() => {
    'beanId': beanId,
    'grinderId': grinderId,
    'method': method.name,
  };

  WorkContext copyWith({
    int? Function()? beanId,
    int? Function()? grinderId,
    BrewMethod? method,
    int? Function()? brewId,
  }) => WorkContext(
    beanId: beanId != null ? beanId() : this.beanId,
    grinderId: grinderId != null ? grinderId() : this.grinderId,
    method: method ?? this.method,
    brewId: brewId != null ? brewId() : this.brewId,
  );

  @override
  bool operator ==(Object other) =>
      other is WorkContext &&
      other.beanId == beanId &&
      other.grinderId == grinderId &&
      other.method == method &&
      other.brewId == brewId;

  @override
  int get hashCode => Object.hash(beanId, grinderId, method, brewId);

  @override
  String toString() =>
      'WorkContext(bean: $beanId, grinder: $grinderId, '
      '${method.name}, brew: $brewId)';
}
