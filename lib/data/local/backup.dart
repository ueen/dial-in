import 'dart:convert';
import 'dart:typed_data';

import 'package:dial_in/data/local/app_database.dart';

/// Why a file could not be imported.
enum BackupProblem { notABackup, tooNew }

class BackupException implements Exception {
  const BackupException(this.problem);

  final BackupProblem problem;

  @override
  String toString() => 'BackupException($problem)';
}

/// The whole app in one JSON file: every table, row by row, photos as
/// base64. Generic on purpose, so a new table or column needs no code here.
abstract final class Backup {
  static const format = 'dial-in-backup';
  static const _blob = r'$b64';

  /// Every row of every table.
  static Future<String> export(AppDatabase db) async {
    final tables = <String, Object?>{};
    for (final t in db.allTables) {
      final name = t.actualTableName;
      final rows = await db.customSelect('SELECT * FROM "$name"').get();
      tables[name] = [
        for (final r in rows)
          {for (final e in r.data.entries) e.key: _encode(e.value)},
      ];
    }
    return jsonEncode({
      'format': format,
      'schema': db.schemaVersion,
      'exported': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    });
  }

  /// Replaces everything with [json]. Reads it fully first, so a bad file
  /// leaves the data as it was. Throws [BackupException].
  static Future<void> restore(AppDatabase db, String json) async {
    final Map<String, Object?> doc;
    try {
      doc = (jsonDecode(json) as Map).cast<String, Object?>();
    } on Object {
      throw const BackupException(BackupProblem.notABackup);
    }
    final schema = doc['schema'];
    final tables = doc['tables'];
    if (doc['format'] != format || schema is! int || tables is! Map) {
      throw const BackupException(BackupProblem.notABackup);
    }
    if (schema > db.schemaVersion) {
      throw const BackupException(BackupProblem.tooNew);
    }
    // Only tables and columns this version knows; older backups simply
    // leave newer columns at their defaults.
    final inserts = <(String, List<Object?>)>[];
    for (final t in db.allTables) {
      final name = t.actualTableName;
      final known = {for (final c in t.$columns) c.name};
      final rows = tables[name];
      if (rows is! List) continue;
      for (final row in rows) {
        if (row is! Map) throw const BackupException(BackupProblem.notABackup);
        final cols = [
          for (final k in row.keys)
            if (known.contains(k)) k as String,
        ];
        if (cols.isEmpty) continue;
        final names = cols.map((c) => '"$c"').join(', ');
        final marks = List.filled(cols.length, '?').join(', ');
        inserts.add((
          'INSERT INTO "$name" ($names) VALUES ($marks)',
          [for (final c in cols) _decode(row[c])],
        ));
      }
    }
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in db.allTables) {
        await db.customStatement('DELETE FROM "${t.actualTableName}"');
      }
      for (final (sql, args) in inserts) {
        await db.customStatement(sql, args);
      }
    });
    // Before v13 a sweet spot only marked its grind good.
    if (schema < 13) await db.confirmSweetSpots();
    db.markTablesUpdated(db.allTables);
  }

  static Object? _encode(Object? v) =>
      v is Uint8List ? {_blob: base64Encode(v)} : v;

  static Object? _decode(Object? v) {
    if (v is Map && v[_blob] is String) {
      return base64Decode(v[_blob] as String);
    }
    if (v is Map || v is List) {
      throw const BackupException(BackupProblem.notABackup);
    }
    return v;
  }
}
