import 'package:drift/native.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/open_database.dart';
import 'package:trainwise/providers/app_state.dart';
import 'package:trainwise/services/sheet_schema.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/sheets_gateway.dart';
import 'package:trainwise/services/train_repository.dart';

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
    for (final r in requests) {
      if (r.addNamedRange case final added?) {
        (files[id]!.namedRanges ??= []).add(added.namedRange!);
      }
    }
  }

  @override
  Future<void> moveIntoFolder(String id, String folder) async => _call('move');
}

TwDatabase memoryDatabase() => TwDatabase(NativeDatabase.memory());

AppState appState(
  TwDatabase db, {
  FakeGateway? gateway,
  Future<String?> Function()? signIn,
  Future<void> Function()? signOut,
  String deviceLanguage = 'en',
  bool persistent = true,
}) => AppState(
  repository: TrainRepository(db),
  storage: StorageInfo('test', isPersistent: persistent),
  signInWithGoogle: signIn ?? () async => 'someone@example.com',
  signOutOfGoogle: signOut ?? () async {},
  setup: SheetSetupService(gateway ?? FakeGateway()),
  deviceLanguage: deviceLanguage,
);
