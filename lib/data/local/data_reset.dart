import 'package:dial_in/data/local/app_database.dart';

/// What Settings → Reset data can clear: one home screen's data each.
enum ResetPart { beans, grind, brew, taste }

/// Clears the data behind some home screens, or all of it.
abstract final class DataReset {
  /// The switches in Settings: a full reset keeps them.
  static const keptSettings = ['haptics_on', 'grind_guess_on'];

  /// Clears [parts]; all of them is a fresh start (switches kept).
  static Future<void> clear(AppDatabase db, Set<ResetPart> parts) async {
    await db.transaction(() async {
      if (parts.containsAll(ResetPart.values)) {
        await _clearAll(db);
        return;
      }
      for (final part in parts) {
        switch (part) {
          // Photos, grinds and notes go with their bean; brews and taste
          // rounds stay without one.
          case ResetPart.beans:
            await db.delete(db.beans).go();
            await _settings(db, "key GLOB 'espressoPlan.[0-9]*'");
            await _settings(db, "key GLOB 'filterPlan.[0-9]*'");
          // Grinds go with their grinder; brews stay without one.
          case ResetPart.grind:
            await db.delete(db.grinders).go();
          case ResetPart.brew:
            await db.delete(db.brews).go();
            await _settings(db, "key LIKE 'espressoPlan.%'");
            await _settings(db, "key LIKE 'filterPlan.%'");
            await db.resetRecipes();
          case ResetPart.taste:
            await db.delete(db.tasteNotes).go();
            await db.delete(db.brewNotes).go();
            await _settings(db, "key LIKE 'brewNote.%'");
        }
      }
    });
    db.markTablesUpdated(db.allTables);
  }

  static Future<void> _clearAll(AppDatabase db) async {
    final kept = await (db.select(
      db.appSettings,
    )..where((t) => t.key.isIn(keptSettings))).get();
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in db.allTables) {
      await db.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    await db.batch((b) => b.insertAll(db.appSettings, kept));
    await db.resetRecipes();
  }

  static Future<void> _settings(AppDatabase db, String where) =>
      db.customStatement('DELETE FROM app_settings WHERE $where');
}
