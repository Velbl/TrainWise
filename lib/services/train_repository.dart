import 'package:drift/drift.dart';

import '../data/database.dart';

/// The signed-in Google account and its spreadsheet. Stored locally, so later
/// starts open the app without Google or a connection.
class Session {
  final String email;
  final String spreadsheetId;
  const Session({required this.email, required this.spreadsheetId});
}

class DeviceCheckSummary {
  final int count;
  final DateTime? last;
  const DeviceCheckSummary(this.count, this.last);
}

/// The only way pages and providers read or write data. It writes to the local
/// database and returns; nothing here waits for the network.
class TrainRepository {
  final TwDatabase _db;
  TrainRepository(this._db);

  static const _language = 'settings.language';
  static const _macros = 'settings.macros';
  static const _intro = 'intro.closed';
  static const _tour = 'intro.tour';
  static const _email = 'session.email';
  static const _spreadsheetId = 'session.spreadsheetId';

  Future<String?> _read(String key) async {
    final query = _db.select(_db.meta)..where((m) => m.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<void> _write(String key, String value) => _db
      .into(_db.meta)
      .insertOnConflictUpdate(MetaCompanion.insert(key: key, value: value));

  Future<String?> language() => _read(_language);
  Future<void> setLanguage(String code) => _write(_language, code);

  Future<bool> macros() async => await _read(_macros) == '1';
  Future<void> setMacros(bool on) => _write(_macros, on ? '1' : '0');

  /// Whether the user closed the first steps on Home.
  Future<bool> introClosed() async => await _read(_intro) == '1';
  Future<void> closeIntro() => _write(_intro, '1');

  /// Whether the user has seen the feature tour.
  Future<bool> tourSeen() async => await _read(_tour) == '1';
  Future<void> markTourSeen() => _write(_tour, '1');

  Future<Session?> session() async {
    final email = await _read(_email);
    final id = await _read(_spreadsheetId);
    return email == null || id == null
        ? null
        : Session(email: email, spreadsheetId: id);
  }

  Future<void> saveSession(Session session) => _db.transaction(() async {
    await _write(_email, session.email);
    await _write(_spreadsheetId, session.spreadsheetId);
  });

  /// Removes the account's data from this device; app settings stay.
  Future<void> clearAccountData() => _db.transaction(() async {
    await (_db.delete(_db.meta)..where(
          (m) => m.key.isIn(const [
            _email,
            _spreadsheetId,
            _intro,
            _tour,
            'sync.lastSuccess',
          ]),
        ))
        .go();
    for (final table in _db.allTables) {
      if (table != _db.meta) await _db.delete(table).go();
    }
  });

  Future<void> addDeviceCheck(DateTime at) => _db
      .into(_db.deviceChecks)
      .insert(DeviceChecksCompanion.insert(createdAt: at));

  Future<DeviceCheckSummary> deviceChecks() async {
    final count = _db.deviceChecks.id.count();
    final last = _db.deviceChecks.createdAt.max();
    final row = await (_db.selectOnly(
      _db.deviceChecks,
    )..addColumns([count, last])).getSingle();
    return DeviceCheckSummary(row.read(count) ?? 0, row.read(last));
  }
}
