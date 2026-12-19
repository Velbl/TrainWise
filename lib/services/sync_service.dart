import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis_auth/googleapis_auth.dart'
    show AccessDeniedException;

import '../data/database.dart';
import 'google_auth_service.dart';
import 'sheet_setup_service.dart';
import 'sheets_gateway.dart';
import 'sync_mapper.dart';

enum SyncProblem {
  /// No connection, or Google failed. Retried automatically.
  unreachable,

  /// Google needs the user to sign in again.
  signInNeeded,

  /// The sheet was deleted or is in the trash.
  sheetMissing,
  incompatible,
}

/// Backs up the local database to the sheet in the background.
///
/// Changes wait in the outbox until Google confirmed them. A batch is one
/// request that Google applies completely or not at all, and before each batch
/// the ids already in the sheet are read, so repeating it adds no duplicates.
class SyncService extends ChangeNotifier {
  final TwDatabase _db;
  final SheetsGateway _gateway;
  final SheetSetupService _setup;
  final DateTime Function() _clock;

  /// Wait after a change, to send a few together. Null turns off automatic
  /// syncing (tests).
  final Duration? debounce;

  late final List<SyncTable> _tables = syncTables(_db);

  SyncService(
    this._db,
    this._gateway,
    this._setup, {
    DateTime Function()? clock,
    this.debounce = const Duration(seconds: 4),
  }) : _clock = clock ?? DateTime.now;

  static const _batchSize = 400;
  static const _lastKey = 'sync.lastSuccess';

  String? _sheetId;
  Map<String, sheets.GridRange>? _ranges;
  bool _pulled = false;
  Future<void>? _running;
  bool _again = false;
  int _failures = 0;
  Timer? _timer;
  StreamSubscription<void>? _changes;

  int _pending = 0;

  /// Records not yet in the sheet.
  int get pending => _pending;

  DateTime? _last;

  /// When everything was last in the sheet.
  DateTime? get lastSuccess => _last;

  SyncProblem? _problem;
  SyncProblem? get problem => _problem;

  /// Technical text of the last problem.
  String? problemDetail;

  bool get isRunning => _running != null;

  /// Something has waited for more than a day, or will wait until the user
  /// does something.
  bool get needsAttention =>
      _problem == SyncProblem.sheetMissing ||
      _problem == SyncProblem.incompatible ||
      _pending > 0 &&
          (_problem == SyncProblem.signInNeeded ||
              _last != null &&
                  _clock().difference(_last!) > const Duration(days: 1));

  /// Starts backing up to [sheetId].
  Future<void> start(String sheetId) async {
    stop();
    _sheetId = sheetId;
    final saved = await (_db.select(
      _db.meta,
    )..where((m) => m.key.equals(_lastKey))).getSingleOrNull();
    _last = DateTime.tryParse(saved?.value ?? '');
    await _count();
    _changes = _db.tableUpdates(TableUpdateQuery.onTable(_db.outbox)).listen((
      _,
    ) async {
      final before = _pending;
      await _count();
      if (_pending > 0 && _pending >= before) _schedule(debounce);
    });
    if (debounce != null) unawaited(sync());
  }

  void stop() {
    _timer?.cancel();
    _changes?.cancel();
    _sheetId = _ranges = _last = _problem = problemDetail = null;
    _pulled = false;
    _pending = _failures = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _changes?.cancel();
    _sheetId = null;
    _disposed = true;
    super.dispose();
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void _schedule(Duration? wait) {
    if (debounce == null || wait == null || _sheetId == null) return;
    _timer?.cancel();
    _timer = Timer(wait, sync);
  }

  Future<void> _count() async {
    final count = _db.outbox.rev.count();
    final row = await (_db.selectOnly(
      _db.outbox,
    )..addColumns([count])).getSingle();
    _pending = _sheetId == null ? 0 : row.read(count) ?? 0;
    notifyListeners();
  }

  /// Sends everything that waits. Never throws: the outcome is in [problem].
  /// With [pull] it also looks for changes made on another device.
  Future<void> sync({bool pull = false}) {
    if (pull) _pulled = false;
    if (_running case final running?) {
      _again = true;
      return running;
    }
    if (_sheetId == null) return Future.value();
    _timer?.cancel();
    final id = _sheetId;
    final run = _run().whenComplete(() {
      _running = null;
      notifyListeners();
      // Another sheet was chosen meanwhile, and its sync had to wait.
      if (_again && _sheetId != null && _sheetId != id) return sync();
    });
    _running = run;
    notifyListeners();
    return run;
  }

  Future<void> _run() async {
    final id = _sheetId!;
    var retriedSignIn = false;
    while (_sheetId == id) {
      _again = false;
      try {
        await _syncOnce(id);
        if (_sheetId != id) return;
        _problem = problemDetail = null;
        _failures = 0;
        if (!_again) return;
      } catch (e) {
        if (_sheetId != id) return;
        if (_isExpired(e) && !retriedSignIn) {
          // Android may hand out a token that just expired: get a new one.
          retriedSignIn = true;
          await _gateway.dropToken();
          continue;
        }
        debugPrint('Sync: $e');
        _problem = switch (e) {
          SignInExpired() => SyncProblem.signInNeeded,
          IncompatibleSheetException() => SyncProblem.incompatible,
          _SheetMissing() => SyncProblem.sheetMissing,
          _ when _isExpired(e) => SyncProblem.signInNeeded,
          _ => SyncProblem.unreachable,
        };
        problemDetail = '$e';
        // The sheet may have changed meanwhile, so check it again next time.
        _ranges = null;
        if (_problem == SyncProblem.unreachable) {
          _schedule(Duration(seconds: 30 * (1 << min(_failures++, 5))));
        }
        return;
      }
    }
  }

  static bool _isExpired(Object e) =>
      e is AccessDeniedException ||
      e is sheets.DetailedApiRequestError && e.status == 401;

  Future<void> _syncOnce(String id) async {
    if (_ranges == null) {
      if (!await _gateway.isUsable(id)) throw const _SheetMissing();
      final metadata = await _setup.verify(id);
      _ranges = {
        for (final r in metadata.namedRanges ?? const <sheets.NamedRange>[])
          if (r.name != null && r.range != null) r.name!: r.range!,
      };
    }
    if (!_pulled) {
      await _pull(id, isCurrent: () => _sheetId == id);
      _pulled = true;
    }
    while (_sheetId == id) {
      final batch =
          await (_db.select(_db.outbox)
                ..orderBy([(t) => OrderingTerm(expression: t.rev)])
                ..limit(_batchSize))
              .get();
      if (batch.isEmpty) break;
      await _push(id, batch);
      if (_sheetId != id) return;
      await (_db.delete(
        _db.outbox,
      )..where((t) => t.rev.isIn(batch.map((b) => b.rev)))).go();
    }
    if (_sheetId != id) return;
    _last = _clock();
    await _db
        .into(_db.meta)
        .insertOnConflictUpdate(
          MetaCompanion.insert(key: _lastKey, value: _last!.toIso8601String()),
        );
    await _count();
  }

  sheets.GridRange _range(SyncTable t) =>
      _ranges![t.spec.namedRange] ??
      (throw const IncompatibleSheetException(null));

  /// Writes the records of [batch] in one request.
  Future<void> _push(String id, List<OutboxRow> batch) async {
    final records = <SyncTable, List<Map<String, dynamic>>>{};
    for (final t in _tables) {
      final ids = [
        for (final b in batch)
          if (b.entity == t.entity) b.recordId,
      ];
      if (ids.isNotEmpty) records[t] = await t.load(_db, ids);
    }
    if (records.isEmpty) return;
    final display = await DisplayValues.load(
      _db,
      records.values.expand((r) => r),
    );
    final existing = await _gateway.readRanges(id, [
      for (final t in records.keys)
        sheets.GridRange(
          sheetId: _range(t).sheetId,
          startRowIndex: 0,
          startColumnIndex: t.idColumn,
          endColumnIndex: t.updatedAtColumn + 1,
        ),
    ]);
    final requests = <sheets.Request>[];
    for (final MapEntry(key: table, value: rows) in records.entries) {
      final sheetId = _range(table).sheetId!;
      final inSheet = {
        for (final (row, cells) in (existing[sheetId] ?? const []).indexed)
          if (row > 0 && cells.length == 2)
            cells[0]: (
              row,
              cells[1] is num ? fromSerial(cells[1]! as num, utc: true) : 0,
            ),
      };
      final added = <sheets.RowData>[];
      for (final record in rows) {
        final found = inSheet[record['id']];
        // Deleted before it was ever backed up: nothing to record.
        if (found == null && record['deletedAt'] != null) continue;
        // Another device has a later version: fetch it instead.
        if (found != null && found.$2 > (record['updatedAt'] as int)) {
          _pulled = false;
          _again = true;
          continue;
        }
        final cells = sheets.RowData(
          values: table.toCells(record, display.of(record)),
        );
        if (found == null) {
          added.add(cells);
        } else {
          requests.add(
            sheets.Request(
              updateCells: sheets.UpdateCellsRequest(
                start: sheets.GridCoordinate(
                  sheetId: sheetId,
                  rowIndex: found.$1,
                  columnIndex: 0,
                ),
                rows: [cells],
                fields: _cellFields,
              ),
            ),
          );
        }
      }
      if (added.isNotEmpty) {
        requests.add(
          sheets.Request(
            appendCells: sheets.AppendCellsRequest(
              sheetId: sheetId,
              rows: added,
              fields: _cellFields,
            ),
          ),
        );
      }
    }
    await _gateway.batchUpdate(id, requests);
  }

  static const _cellFields = 'userEnteredValue,userEnteredFormat.numberFormat';

  /// Fills this device from the sheet of a new sign-in. [save] runs in the
  /// same transaction, so the restore is complete or didn't happen.
  Future<void> restore(String id, Future<void> Function() save) async {
    final metadata = await _setup.verify(id);
    _ranges = {
      for (final r in metadata.namedRanges ?? const <sheets.NamedRange>[])
        if (r.name != null && r.range != null) r.name!: r.range!,
    };
    await _pull(id, isCurrent: () => true, also: save);
  }

  /// Takes over records that are newer in the sheet.
  Future<void> _pull(
    String id, {
    required bool Function() isCurrent,
    Future<void> Function()? also,
  }) async {
    final data = await _gateway.readRanges(id, [
      for (final t in _tables) _range(t),
    ]);
    await _db.transaction(() async {
      if (!isCurrent()) return;
      for (final table in _tables) {
        final rows = data[_range(table).sheetId] ?? const [];
        final local = await table.versions(_db);
        for (final (i, row) in rows.indexed) {
          if (i == 0 || row.isEmpty) continue;
          final record = table.fromCells(row);
          if (record == null) {
            debugPrint('Sync: ${table.spec.title} row ${i + 1} is unreadable');
            continue;
          }
          final at = record['updatedAt'] as int;
          if (at <= (local[record['id']] ?? -1)) continue;
          local[record['id'] as String] = at;
          await table.save(_db, record);
        }
      }
      await also?.call();
    });
  }

  /// Queues every record again, for a new sheet.
  Future<void> queueEverything() => _db.transaction(() async {
    for (final table in _tables) {
      final planned = table.table == _db.sets
          ? {
              for (final s
                  in await (_db.select(_db.sets)..where(
                        (t) => t.done.equals(false) & t.deletedAt.isNull(),
                      ))
                      .get())
                s.id,
            }
          : const <String>{};
      for (final id in (await table.versions(_db)).keys) {
        if (planned.contains(id)) continue;
        await _db
            .into(_db.outbox)
            .insert(
              OutboxCompanion.insert(entity: table.entity, recordId: id),
              mode: InsertMode.insertOrReplace,
            );
      }
    }
  });
}

class _SheetMissing implements Exception {
  const _SheetMissing();
  @override
  String toString() => 'The TrainWise sheet was deleted or is in the trash.';
}
