import 'package:dial_in/domain/brew/brew_method.dart';
import 'package:dial_in/domain/grind/grinder_scale.dart';
import 'package:meta/meta.dart';

enum GrinderType { hand, electric }

/// A grinder the user owns, set up once through the grinder dialog.
@immutable
class Grinder {
  const Grinder({
    required this.id,
    required this.name,
    required this.scale,
    this.type = GrinderType.hand,
    this.capColor = defaultCapColor,
    this.espressoHint,
    this.filterHint,
    this.fixStepClicks = 1,
    this.position = 0,
  });

  /// `id` of a grinder that has not been saved yet.
  static const unsaved = 0;

  /// Accent yellow, as ARGB.
  static const defaultCapColor = 0xFFFFD25E;

  final int id;
  final String name;
  final GrinderType type;
  final GrinderScale scale;

  /// Colour of the dial's cap, as ARGB (the domain has no Flutter colours).
  final int capColor;

  /// Calibration points in clicks ("espresso is around 1.2").
  final int? espressoHint;
  final int? filterHint;

  /// Clicks per taste-fix step ("my grinder needs 2 clicks to notice").
  final int fixStepClicks;

  /// Where the physical dial was last left, in clicks.
  final int position;

  bool get isSaved => id != unsaved;

  int? hintFor(BrewMethod method) => switch (method) {
    BrewMethod.espresso => espressoHint,
    BrewMethod.filter => filterHint,
  };

  Grinder copyWith({
    int? id,
    String? name,
    GrinderType? type,
    GrinderScale? scale,
    int? capColor,
    int? Function()? espressoHint,
    int? Function()? filterHint,
    int? fixStepClicks,
    int? position,
  }) => Grinder(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    scale: scale ?? this.scale,
    capColor: capColor ?? this.capColor,
    espressoHint: espressoHint != null ? espressoHint() : this.espressoHint,
    filterHint: filterHint != null ? filterHint() : this.filterHint,
    fixStepClicks: fixStepClicks ?? this.fixStepClicks,
    position: position ?? this.position,
  );

  /// Keeps hints and position inside the scale after it changed.
  Grinder fitToScale() => copyWith(
    position: scale.clamp(position),
    espressoHint: () =>
        espressoHint == null ? null : scale.clamp(espressoHint!),
    filterHint: () => filterHint == null ? null : scale.clamp(filterHint!),
  );

  @override
  bool operator ==(Object other) =>
      other is Grinder &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.scale == scale &&
      other.capColor == capColor &&
      other.espressoHint == espressoHint &&
      other.filterHint == filterHint &&
      other.fixStepClicks == fixStepClicks &&
      other.position == position;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    scale,
    capColor,
    espressoHint,
    filterHint,
    fixStepClicks,
    position,
  );
}
