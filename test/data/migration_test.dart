import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v3 → v4 keeps beans, drops the image path, adds photos', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute('''
              CREATE TABLE beans (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                title TEXT NULL,
                roast_level TEXT NOT NULL,
                roast_date INTEGER NULL,
                image_path TEXT NULL,
                created_at INTEGER NOT NULL
              )''')
            ..execute(
              'INSERT INTO beans (title, roast_level, created_at) '
              "VALUES ('Demo · Ethiopia Guji', 'mediumLight', 1795000000)",
            )
            ..userVersion = 3;
        },
      ),
    );
    addTearDown(db.close);

    final repo = DriftBeanRepository(db);
    final beans = await repo.watchAll().first;
    expect(beans.single.title, 'Demo · Ethiopia Guji');
    expect(beans.single.roastLevel, RoastLevel.mediumLight);
    expect(beans.single.hasPhoto, isFalse);

    final columns = await db
        .customSelect("SELECT name FROM pragma_table_info('beans')")
        .map((r) => r.read<String>('name'))
        .get();
    expect(columns, isNot(contains('image_path')));
    expect(columns, contains('photo_at'));
    expect(await db.select(db.beanPhotos).get(), isEmpty);
  });
}
