import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';

/// The only way synced records are written: the row and its entry in the
/// outbox go into the same transaction, so nothing can miss the backup.
class SyncedStore {
  final TwDatabase db;
  final DateTime Function() clock;
  final String Function() newId;
  SyncedStore(this.db, {DateTime Function()? clock, String Function()? newId})
    : clock = clock ?? DateTime.now,
      newId = newId ?? const Uuid().v4;

  /// Later than [old] even when the phone's clock was set back.
  int stamp([int old = 0]) => max(clock().millisecondsSinceEpoch, old + 1);

  /// Call inside a transaction.
  Future<void> put<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> row, {
    bool queue = true,
  }) async {
    await db.upsert(table, row);
    if (!queue) return;
    await db
        .into(db.outbox)
        .insert(
          OutboxCompanion.insert(entity: table.actualTableName, recordId: id),
          mode: InsertMode.insertOrReplace,
        );
  }
}
