import 'package:meta/meta.dart';

/// The grid's columns: how far the coffee was extracted (CLAUDE.md §7).
enum Extraction {
  /// Under-extracted: sharp, at the tip and sides, gone within 5 s.
  sour,
  balanced,

  /// Over-extracted: builds late at the back, dry, still there after 5 s.
  bitter,
}

/// The grid's rows: body / concentration. Espresso calls them thick, silky
/// and watery; filter calls them strong, medium and weak.
enum Strength { strong, medium, weak }

/// What the cup tasted like: one cell of the 3×3 grid, or sour and bitter at
/// once (channeling, §7).
@immutable
sealed class Taste {
  const Taste();

  /// Stable code for storage: `sour.strong`, `channeling`.
  String get code;

  static Taste fromCode(String code) {
    if (code == const Channeling().code) return const Channeling();
    final [extraction, strength] = code.split('.');
    return CupTaste(
      Extraction.values.byName(extraction),
      Strength.values.byName(strength),
    );
  }
}

/// One cell of the grid.
final class CupTaste extends Taste {
  const CupTaste(this.extraction, this.strength);

  final Extraction extraction;
  final Strength strength;

  /// The middle cell: sweet, round, long finish.
  bool get isSweetSpot =>
      extraction == Extraction.balanced && strength == Strength.medium;

  @override
  String get code => '${extraction.name}.${strength.name}';

  @override
  bool operator ==(Object other) =>
      other is CupTaste &&
      other.extraction == extraction &&
      other.strength == strength;

  @override
  int get hashCode => Object.hash(extraction, strength);

  @override
  String toString() => 'CupTaste($code)';
}

/// Sour and bitter at once: the water found a path through the puck or bed.
final class Channeling extends Taste {
  const Channeling();

  @override
  String get code => 'channeling';

  @override
  bool operator ==(Object other) => other is Channeling;

  @override
  int get hashCode => (Channeling).hashCode;

  @override
  String toString() => 'Channeling()';
}
