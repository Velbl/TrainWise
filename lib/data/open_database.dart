import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'database.dart';

/// How the open database is stored on this device.
class StorageInfo {
  final String kind;

  /// False when the browser offers no lasting storage: everything logged would
  /// be gone after closing the tab, so the app must refuse to be used.
  final bool isPersistent;

  const StorageInfo(this.kind, {required this.isPersistent});
}

/// Opens the local database. Throws when it can't be opened; the caller shows
/// the error and never deletes the file.
Future<(TwDatabase, StorageInfo)> openTwDatabase() async {
  var info = const StorageInfo('SQLite', isPersistent: true);
  final db = TwDatabase(
    driftDatabase(
      // FinWise shares this origin on GitHub Pages, hence the prefix.
      name: 'trainwise',
      native: DriftNativeOptions(
        setup: (raw) {
          // WAL with FULL sync: a saved set survives a crash or a dead battery.
          raw.execute('PRAGMA journal_mode = WAL');
          raw.execute('PRAGMA synchronous = FULL');
        },
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
        onResult: (result) {
          final chosen = result.chosenImplementation;
          info = StorageInfo(
            chosen.name,
            isPersistent: chosen.storageApi != null,
          );
          debugPrint('Storage: ${chosen.name}');
        },
      ),
    ),
  );
  // The database opens on first use; force it so errors surface here.
  await db.customSelect('SELECT 1').get();
  return (db, info);
}
