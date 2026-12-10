import 'dart:typed_data';

import 'package:dial_in/data/local/app_database.dart';
import 'package:dial_in/data/local/backup.dart';
import 'package:dial_in/data/local/drift_repositories.dart';
import 'package:dial_in/domain/beans/bean.dart';
import 'package:dial_in/domain/roast_level.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase a;
  late AppDatabase b;

  setUp(() {
    a = AppDatabase(NativeDatabase.memory());
    b = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  test('a backup brings beans, photos and settings across', () async {
    final beans = DriftBeanRepository(a);
    final id = (await beans.add(
      const BeanDraft(title: 'Kenya', roastLevel: RoastLevel.light),
    )).id;
    final photo = Uint8List.fromList([1, 2, 3, 250]);
    await beans.setPhoto(id, photo);
    await DriftSettingsRepository(a).write('haptics_on', 'false');
    await DriftBeanRepository(b).add(
      const BeanDraft(title: 'Old', roastLevel: RoastLevel.dark),
    );

    await Backup.restore(b, await Backup.export(a));

    final restored = await DriftBeanRepository(b).watchAll().first;
    expect(restored.map((x) => x.title), ['Kenya']);
    expect(await DriftBeanRepository(b).watchPhoto(id).first, photo);
    expect(await DriftSettingsRepository(b).read('haptics_on'), 'false');
  });

  test('anything else is refused and changes nothing', () async {
    await DriftBeanRepository(b).add(
      const BeanDraft(title: 'Keep', roastLevel: RoastLevel.medium),
    );
    for (final bad in [
      'nope',
      '{"format":"other","schema":1,"tables":{}}',
      '{"format":"dial-in-backup","schema":1,"tables":{"beans":[1]}}',
    ]) {
      await expectLater(
        Backup.restore(b, bad),
        throwsA(
          isA<BackupException>().having(
            (e) => e.problem,
            'problem',
            BackupProblem.notABackup,
          ),
        ),
      );
    }
    await expectLater(
      Backup.restore(b, '{"format":"dial-in-backup","schema":999,"tables":{}}'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.tooNew,
        ),
      ),
    );
    final left = await DriftBeanRepository(b).watchAll().first;
    expect(left.single.title, 'Keep');
  });
}
