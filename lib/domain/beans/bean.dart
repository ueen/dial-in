import 'package:dial_in/domain/roast_level.dart';
import 'package:meta/meta.dart';

/// A bag of beans. Only the roast level is required; everything else is
/// optional so adding a bean stays quick.
@immutable
class Bean {
  const Bean({
    required this.id,
    required this.roastLevel,
    required this.createdAt,
    this.title,
    this.roastDate,
    this.imagePath,
  });

  final int id;
  final String? title;
  final RoastLevel roastLevel;
  final DateTime? roastDate;
  final String? imagePath;
  final DateTime createdAt;

  /// Whether the user gave this bean a title (otherwise the UI shows
  /// "Bean #id").
  bool get hasTitle => title != null && title!.trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is Bean &&
      other.id == id &&
      other.title == title &&
      other.roastLevel == roastLevel &&
      other.roastDate == roastDate &&
      other.imagePath == imagePath &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, title, roastLevel, roastDate, imagePath, createdAt);
}

/// What is needed to create a [Bean]; the repository assigns id and date.
@immutable
class NewBean {
  const NewBean({required this.roastLevel, this.title, this.roastDate});

  final String? title;
  final RoastLevel roastLevel;
  final DateTime? roastDate;
}
