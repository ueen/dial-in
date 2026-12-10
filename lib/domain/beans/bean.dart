import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// A bag of beans. Only the roast level is required; everything else is
/// optional so adding a bean stays quick (CLAUDE.md §11.3).
@immutable
class Bean {
  const Bean({
    required this.id,
    required this.roastLevel,
    required this.createdAt,
    this.title,
    this.roastDate,
    this.photoAt,
    this.empty = false,
  });

  final int id;
  final String? title;
  final RoastLevel roastLevel;
  final DateTime? roastDate;

  /// When the square label photo was last set; `null` without a photo.
  /// The photo itself is loaded on demand (it is a few dozen KB).
  final DateTime? photoAt;
  final DateTime createdAt;

  /// The bag is used up: shown greyed, after the others.
  final bool empty;

  /// Whether the user gave this bean a title (otherwise the UI shows
  /// "Bean #id").
  bool get hasTitle => title != null && title!.trim().isNotEmpty;

  bool get hasPhoto => photoAt != null;

  /// The editable fields, to start an edit from.
  BeanDraft get draft => BeanDraft(
    roastLevel: roastLevel,
    title: title,
    roastDate: roastDate,
    empty: empty,
  );

  @override
  bool operator ==(Object other) =>
      other is Bean &&
      other.id == id &&
      other.title == title &&
      other.roastLevel == roastLevel &&
      other.roastDate == roastDate &&
      other.photoAt == photoAt &&
      other.createdAt == createdAt &&
      other.empty == empty;

  @override
  int get hashCode =>
      Object.hash(id, title, roastLevel, roastDate, photoAt, createdAt, empty);
}

/// The fields a user edits on a [Bean]; the repository assigns id and dates.
@immutable
class BeanDraft {
  const BeanDraft({
    required this.roastLevel,
    this.title,
    this.roastDate,
    this.empty = false,
  });

  final String? title;
  final RoastLevel roastLevel;
  final DateTime? roastDate;
  final bool empty;

  /// The title trimmed, or `null` when it is blank.
  /// The same bag, marked [empty] or not.
  BeanDraft withEmpty({required bool empty}) => BeanDraft(
    title: title,
    roastLevel: roastLevel,
    roastDate: roastDate,
    empty: empty,
  );

  String? get cleanTitle {
    final t = title?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// The roast date without its time of day.
  DateTime? get cleanRoastDate {
    final d = roastDate;
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }
}
