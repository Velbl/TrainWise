import 'package:flutter/foundation.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;

import 'sheet_schema.dart';
import 'sheets_gateway.dart';
import 'template_service.dart';

/// The user's sheet was made by another app version, or isn't readable.
class IncompatibleSheetException implements Exception {
  final String? version;
  const IncompatibleSheetException(this.version);
  @override
  String toString() => 'Incompatible TrainWise sheet (schema $version)';
}

class SheetSetupResult {
  final String spreadsheetId;
  final bool created;
  const SheetSetupResult(this.spreadsheetId, {required this.created});
}

/// Finds the user's TrainWise sheet, or creates it when there is none.
class SheetSetupService {
  final SheetsGateway _gateway;
  final TemplateService _template;
  const SheetSetupService(
    this._gateway, [
    this._template = const TemplateService(),
  ]);

  /// Throws when the search fails, and then creates nothing: treating an
  /// error as "no sheet" would give the user a second one. Safe to repeat.
  Future<SheetSetupResult> ensureSpreadsheet() async {
    final existing = choose(
      await _gateway.findSpreadsheets(SheetSchema.fileName),
    );
    if (existing != null) {
      await verify(existing.id);
      return SheetSetupResult(existing.id, created: false);
    }

    final created = await _gateway.create(_template.build());
    final id = created.spreadsheetId;
    if (id == null) throw StateError('Google returned no spreadsheet id.');
    await _addMissingNamedRanges(id, created);
    await _optional(
      'format',
      () => _gateway.batchUpdate(id, _template.formatRequests()),
    );
    // Outside the folder the sheet still works and is still found.
    await _optional(
      'move',
      () => _gateway.moveIntoFolder(id, SheetSchema.fileName),
    );
    return SheetSetupResult(id, created: true);
  }

  /// A file named exactly "TrainWise" wins, else the oldest match.
  static SheetFile? choose(List<SheetFile> files) =>
      files.where((f) => f.name == SheetSchema.fileName).firstOrNull ??
      files.firstOrNull;

  /// Checks that this app version can use the sheet. Returns its metadata.
  Future<sheets.Spreadsheet> verify(String id) async {
    var metadata = await _gateway.metadata(id);
    // Also finishes a creation that was interrupted before its ranges.
    if (await _addMissingNamedRanges(id, metadata)) {
      metadata = await _gateway.metadata(id);
    }
    final version = await _gateway.readCell(id, SheetSchema.rangeSchemaVersion);
    if (int.tryParse(version ?? '') != SheetSchema.version) {
      throw IncompatibleSheetException(version);
    }
    return metadata;
  }

  Future<bool> _addMissingNamedRanges(String id, sheets.Spreadsheet s) async {
    final present = {
      for (final r in s.namedRanges ?? const <sheets.NamedRange>[]) r.name,
    };
    final sheetIds = {
      for (final x in s.sheets ?? const <sheets.Sheet>[]) x.properties?.sheetId,
    };
    final missing = [
      for (final r in _template.namedRanges().values)
        if (!present.contains(r.name)) r,
    ];
    if (missing.isEmpty) return false;
    if (missing.any((r) => !sheetIds.contains(r.range!.sheetId))) {
      throw const IncompatibleSheetException(null);
    }
    await _gateway.batchUpdate(id, [
      for (final r in missing)
        sheets.Request(
          addNamedRange: sheets.AddNamedRangeRequest(namedRange: r),
        ),
    ]);
    return true;
  }

  Future<void> _optional(String what, Future<void> Function() step) async {
    try {
      await step();
    } catch (e) {
      debugPrint('Sheet setup: $what failed: $e');
    }
  }
}
