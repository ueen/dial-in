import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:meta/meta.dart';

/// A grinder the user owns. Setting it up only asks for a name and the
/// dial's [scale]; where espresso or filter sits is learned from the
/// settings saved in practice (see `suggestGrind`).
@immutable
class Grinder {
  const Grinder({
    required this.id,
    required this.name,
    required this.scale,
    this.fixStepClicks = 1,
    this.position = 0,
  });

  /// `id` of a grinder that has not been saved yet.
  static const unsaved = 0;

  final int id;
  final String name;
  final GrinderScale scale;

  /// Clicks per taste-fix step ("my grinder needs 2 clicks to notice").
  final int fixStepClicks;

  /// Where the physical dial was last left, in ticks
  /// ([GrinderScale.ticksPerClick] per click).
  final int position;

  bool get isSaved => id != unsaved;

  Grinder copyWith({
    int? id,
    String? name,
    GrinderScale? scale,
    int? fixStepClicks,
    int? position,
  }) => Grinder(
    id: id ?? this.id,
    name: name ?? this.name,
    scale: scale ?? this.scale,
    fixStepClicks: fixStepClicks ?? this.fixStepClicks,
    position: position ?? this.position,
  );

  /// Keeps the position inside the scale after it changed.
  Grinder fitToScale() => copyWith(position: scale.snap(position));

  @override
  bool operator ==(Object other) =>
      other is Grinder &&
      other.id == id &&
      other.name == name &&
      other.scale == scale &&
      other.fixStepClicks == fixStepClicks &&
      other.position == position;

  @override
  int get hashCode => Object.hash(id, name, scale, fixStepClicks, position);
}
