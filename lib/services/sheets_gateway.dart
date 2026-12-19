import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;

import 'google_auth_service.dart';

class SheetFile {
  final String id;
  final String name;
  const SheetFile(this.id, this.name);
}

/// The Google calls the app makes. Every method throws on failure: an error
/// must never look like an empty result.
abstract class SheetsGateway {
  /// App-created spreadsheets whose name contains [name], oldest first.
  Future<List<SheetFile>> findSpreadsheets(String name);
  Future<sheets.Spreadsheet> create(sheets.Spreadsheet spreadsheet);

  /// Sheet properties and named ranges, without cell data.
  Future<sheets.Spreadsheet> metadata(String id);

  /// First cell of [range] as text, or null when empty.
  Future<String?> readCell(String id, String range);
  Future<void> batchUpdate(String id, List<sheets.Request> requests);
  Future<void> moveIntoFolder(String id, String folder);
}

class GoogleSheetsGateway implements SheetsGateway {
  final GoogleAuthService _auth;
  GoogleSheetsGateway(this._auth);

  static const _sheetMime = 'application/vnd.google-apps.spreadsheet';
  static const _folderMime = 'application/vnd.google-apps.folder';

  Future<sheets.SheetsApi> _sheets() async =>
      sheets.SheetsApi(await _auth.client());
  Future<drive.DriveApi> _drive() async => drive.DriveApi(await _auth.client());

  @override
  Future<List<SheetFile>> findSpreadsheets(String name) async {
    final api = await _drive();
    final found = <SheetFile>[];
    String? page;
    do {
      final response = await api.files.list(
        q:
            "name contains '$name' and mimeType = '$_sheetMime' "
            'and trashed = false',
        spaces: 'drive',
        orderBy: 'createdTime',
        pageToken: page,
        $fields: 'nextPageToken, files(id, name)',
      );
      for (final f in response.files ?? const <drive.File>[]) {
        if (f.id != null) found.add(SheetFile(f.id!, f.name ?? ''));
      }
      page = response.nextPageToken;
    } while (page != null);
    return found;
  }

  @override
  Future<sheets.Spreadsheet> create(sheets.Spreadsheet spreadsheet) async =>
      (await _sheets()).spreadsheets.create(spreadsheet);

  @override
  Future<sheets.Spreadsheet> metadata(String id) async =>
      (await _sheets()).spreadsheets.get(
        id,
        $fields: 'spreadsheetId,sheets.properties(sheetId,title),namedRanges',
      );

  @override
  Future<String?> readCell(String id, String range) async {
    final result = await (await _sheets()).spreadsheets.values.get(id, range);
    return result.values?.firstOrNull?.firstOrNull?.toString();
  }

  @override
  Future<void> batchUpdate(String id, List<sheets.Request> requests) async {
    if (requests.isEmpty) return;
    await (await _sheets()).spreadsheets.batchUpdate(
      sheets.BatchUpdateSpreadsheetRequest(requests: requests),
      id,
    );
  }

  @override
  Future<void> moveIntoFolder(String id, String folder) async {
    final api = await _drive();
    final existing = await api.files.list(
      q: "name = '$folder' and mimeType = '$_folderMime' and trashed = false",
      spaces: 'drive',
      orderBy: 'createdTime',
      $fields: 'files(id)',
    );
    final folderId =
        existing.files?.firstOrNull?.id ??
        (await api.files.create(
          drive.File(name: folder, mimeType: _folderMime),
        )).id;
    final file = await api.files.get(id, $fields: 'parents') as drive.File;
    final parents = (file.parents ?? const <String>[])
        .where((p) => p != folderId)
        .join(',');
    await api.files.update(
      drive.File(),
      id,
      addParents: folderId,
      removeParents: parents.isEmpty ? null : parents,
    );
  }
}
