import 'package:drift/native.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/open_database.dart';
import 'package:trainwise/providers/app_state.dart';
import 'package:trainwise/services/food_repository.dart';
import 'package:trainwise/services/google_auth_service.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/sheet_schema.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/sheets_gateway.dart';
import 'package:trainwise/services/sync_service.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';

/// An in-memory Google Drive that can fail at any call.
class FakeGateway implements SheetsGateway {
  final Map<String, sheets.Spreadsheet> files = {};
  final List<String> calls = [];
  final Set<String> failing = {};

  /// Simulates Google ignoring named ranges on creation.
  bool dropNamedRanges = false;
  String? schemaVersion = '${SheetSchema.version}';

  void _call(String name) {
    calls.add(name);
    if (failing.contains(name)) throw Exception('$name failed');
  }

  @override
  Future<List<SheetFile>> findSpreadsheets(String name) async {
    _call('find');
    return [
      for (final MapEntry(key: id, value: s) in files.entries)
        if (s.properties!.title!.contains(name))
          SheetFile(id, s.properties!.title!),
    ];
  }

  @override
  Future<sheets.Spreadsheet> create(sheets.Spreadsheet spreadsheet) async {
    _call('create');
    spreadsheet.spreadsheetId = 'sheet${files.length + 1}';
    if (dropNamedRanges) spreadsheet.namedRanges = null;
    return files[spreadsheet.spreadsheetId!] = spreadsheet;
  }

  @override
  Future<sheets.Spreadsheet> metadata(String id) async {
    _call('metadata');
    return files[id]!;
  }

  @override
  Future<String?> readCell(String id, String range) async {
    _call('read');
    return schemaVersion;
  }

  @override
  Future<void> batchUpdate(String id, List<sheets.Request> requests) async {
    _call('update');
    await duringWrite?.call();
    for (final r in requests) {
      if (r.addNamedRange case final added?) {
        (files[id]!.namedRanges ??= []).add(added.namedRange!);
      }
      if (r.updateCells case final u?) {
        tables[u.start!.sheetId!]![u.start!.rowIndex!] = _values(
          u.rows!.single,
        );
      }
      if (r.appendCells case final a?) {
        (tables[a.sheetId!] ??= [
          ['header'],
        ]).addAll(a.rows!.map(_values));
      }
    }
    if (loseAnswers) throw Exception('connection lost after the write');
  }

  /// Written rows by sheet id; row 0 is the header.
  final Map<int, List<List<Object?>>> tables = {};

  /// Simulates a connection that breaks after Google did the work.
  bool loseAnswers = false;

  /// Runs while a write is under way.
  Future<void> Function()? duringWrite;
  bool usable = true;
  int expiredAnswers = 0;
  bool signInExpired = false;

  static List<Object?> _values(sheets.RowData row) => [
    for (final c in row.values!)
      c.userEnteredValue?.stringValue ??
          c.userEnteredValue?.numberValue ??
          c.userEnteredValue?.boolValue ??
          '',
  ];

  /// Rows of a table as header -> value, without the header row.
  List<Map<String, Object?>> rows(String range) {
    final i = SheetSchema.tables.indexWhere((t) => t.namedRange == range);
    final spec = SheetSchema.tables[i];
    return [
      for (final row in (tables[10 + i] ?? const []).skip(1))
        Map.fromIterables(spec.headers, row),
    ];
  }

  @override
  Future<bool> isUsable(String id) async {
    _call('usable');
    if (signInExpired) throw const SignInExpired();
    return usable;
  }

  @override
  Future<void> dropToken() async => _call('dropToken');

  @override
  Future<Map<int, List<List<Object?>>>> readRanges(
    String id,
    List<sheets.GridRange> ranges,
  ) async {
    _call('readRanges');
    if (expiredAnswers > 0) {
      expiredAnswers--;
      throw sheets.DetailedApiRequestError(401, 'expired');
    }
    return {
      for (final r in ranges)
        r.sheetId!: [
          for (final row in tables[r.sheetId!] ?? const <List<Object?>>[])
            row.length < r.endColumnIndex!
                ? const []
                : row.sublist(r.startColumnIndex!, r.endColumnIndex),
        ],
    };
  }

  @override
  Future<void> moveIntoFolder(String id, String folder) async => _call('move');
}

TwDatabase memoryDatabase() => TwDatabase(NativeDatabase.memory());

SyncService syncService(TwDatabase db, FakeGateway gateway) =>
    SyncService(db, gateway, SheetSetupService(gateway), debounce: null);

AppState appState(
  TwDatabase db, {
  FakeGateway? gateway,
  Future<String?> Function()? signIn,
  Future<void> Function()? signOut,
  String deviceLanguage = 'en',
  bool persistent = true,
  bool tour = false,
}) {
  final google = gateway ?? FakeGateway();
  final training = TrainingRepository(db);
  return AppState(
    repository: TrainRepository(db),
    storage: StorageInfo('test', isPersistent: persistent),
    signInWithGoogle: signIn ?? () async => 'someone@example.com',
    signOutOfGoogle: signOut ?? () async {},
    setup: SheetSetupService(google),
    training: training,
    progress: ProgressRepository(db, training),
    food: FoodRepository(db),
    sync: syncService(db, google),
    deviceLanguage: deviceLanguage,
    tourOnFirstOpen: tour,
  );
}
