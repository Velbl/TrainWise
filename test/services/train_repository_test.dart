import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/services/train_repository.dart';

void main() {
  late Directory folder;
  late File file;
  setUp(() {
    folder = Directory.systemTemp.createTempSync('trainwise_test');
    file = File('${folder.path}/test.db');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Runs [body] on a freshly opened database, as after an app start.
  Future<T> start<T>(Future<T> Function(TrainRepository) body) async {
    final db = TwDatabase(NativeDatabase(file));
    try {
      return await body(TrainRepository(db));
    } finally {
      await db.close();
    }
  }

  const session = Session(email: 'a@example.com', spreadsheetId: 's1');

  test('a new device has no session, language or records', () async {
    await start((r) async {
      expect(await r.session(), isNull);
      expect(await r.language(), isNull);
      expect((await r.deviceChecks()).count, 0);
      expect((await r.deviceChecks()).last, isNull);
    });
  });

  test('everything saved is there after a restart', () async {
    final at = DateTime(2026, 1, 2, 3, 4, 5);
    await start((r) async {
      await r.saveSession(session);
      await r.setLanguage('sr');
      await r.addDeviceCheck(at);
    });
    await start((r) async {
      expect((await r.session())!.email, 'a@example.com');
      expect((await r.session())!.spreadsheetId, 's1');
      expect(await r.language(), 'sr');
      final checks = await r.deviceChecks();
      expect(checks.count, 1);
      expect(checks.last, at);
    });
  });

  test('signing out removes account data but keeps the language', () async {
    await start((r) async {
      await r.saveSession(session);
      await r.setLanguage('sr');
      await r.addDeviceCheck(DateTime(2026));
      await r.clearAccountData();
    });
    await start((r) async {
      expect(await r.session(), isNull);
      expect((await r.deviceChecks()).count, 0);
      expect(await r.language(), 'sr');
    });
  });
}
