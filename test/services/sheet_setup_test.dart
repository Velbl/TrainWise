import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:trainwise/services/sheet_schema.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/sheets_gateway.dart';
import 'package:trainwise/services/template_service.dart';

import '../support/fakes.dart';

void main() {
  late FakeGateway google;
  late SheetSetupService setup;
  setUp(() {
    google = FakeGateway();
    setup = SheetSetupService(google);
  });

  group('finding or creating the sheet', () {
    test('a new user gets one sheet in the TrainWise folder', () async {
      final result = await setup.ensureSpreadsheet();
      expect(result.created, isTrue);
      expect(google.files, hasLength(1));
      expect(google.calls, containsAllInOrder(['find', 'create', 'move']));
    });

    test('the second sign-in reuses the sheet', () async {
      final first = await setup.ensureSpreadsheet();
      final second = await setup.ensureSpreadsheet();
      expect(second.created, isFalse);
      expect(second.spreadsheetId, first.spreadsheetId);
      expect(google.files, hasLength(1));
    });

    test('a failed search creates nothing', () async {
      google.failing.add('find');
      await expectLater(setup.ensureSpreadsheet(), throwsException);
      expect(google.calls, ['find']);
      expect(google.files, isEmpty);
    });

    test('failed looks or folder still leave a usable sheet', () async {
      google.failing.addAll(['update', 'move']);
      final result = await setup.ensureSpreadsheet();
      expect(result.created, isTrue);
    });

    test('missing named ranges are added right after creation', () async {
      google.dropNamedRanges = true;
      final result = await setup.ensureSpreadsheet();
      final names = google.files[result.spreadsheetId]!.namedRanges!.map(
        (r) => r.name,
      );
      expect(names, containsAll(SheetSchema.tables.map((t) => t.namedRange)));
    });

    test(
      'a creation interrupted before its ranges is finished later',
      () async {
        google
          ..dropNamedRanges = true
          ..failing.add('update');
        await expectLater(setup.ensureSpreadsheet(), throwsException);
        google.failing.clear();
        final result = await setup.ensureSpreadsheet();
        expect(result.created, isFalse);
        expect(google.files, hasLength(1));
        expect(google.files.values.single.namedRanges, isNotEmpty);
      },
    );

    test('a sheet with another schema version is refused', () async {
      await setup.ensureSpreadsheet();
      google.schemaVersion = '${SheetSchema.version + 1}';
      await expectLater(
        setup.ensureSpreadsheet(),
        throwsA(isA<IncompatibleSheetException>()),
      );
    });

    test('a foreign sheet named TrainWise is refused, not changed', () async {
      google.files['x'] = sheets.Spreadsheet(
        spreadsheetId: 'x',
        properties: sheets.SpreadsheetProperties(title: 'TrainWise'),
        sheets: [sheets.Sheet(properties: sheets.SheetProperties(sheetId: 0))],
      );
      await expectLater(
        setup.ensureSpreadsheet(),
        throwsA(isA<IncompatibleSheetException>()),
      );
      expect(google.calls, isNot(contains('update')));
    });

    test('the exact name wins over an older copy', () {
      const files = [
        SheetFile('1', 'TrainWise copy'),
        SheetFile('2', 'TrainWise'),
      ];
      expect(SheetSetupService.choose(files)!.id, '2');
      expect(SheetSetupService.choose(files.sublist(0, 1))!.id, '1');
      expect(SheetSetupService.choose(const []), isNull);
    });
  });

  group('template', () {
    final sheet = const TemplateService().build();

    test('has every table with its header row', () {
      for (final table in SheetSchema.tables) {
        final s = sheet.sheets!.singleWhere(
          (s) => s.properties!.title == table.title,
        );
        final header = s.data!.single.rowData!.single.values!.map(
          (c) => c.userEnteredValue!.stringValue,
        );
        expect(header, table.headers);
      }
    });

    test('sheet ids and positions are unique', () {
      final ids = sheet.sheets!.map((s) => s.properties!.sheetId).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(
        sheet.sheets!.map((s) => s.properties!.index),
        List.generate(ids.length, (i) => i),
      );
    });

    test('named ranges point to existing sheets', () {
      final ids = sheet.sheets!.map((s) => s.properties!.sheetId).toSet();
      for (final r in sheet.namedRanges!) {
        expect(ids, contains(r.range!.sheetId), reason: r.name);
      }
    });

    test('uses a locale with a decimal point', () {
      expect(sheet.properties!.locale, 'en_GB');
    });
  });

  group('schema', () {
    test('named ranges and titles are unique', () {
      final names = SheetSchema.tables.map((t) => t.namedRange);
      final titles = SheetSchema.tables.map((t) => t.title);
      expect(names.toSet(), hasLength(names.length));
      expect(titles.toSet(), hasLength(titles.length));
    });

    test('every table can be synced and has no repeated column', () {
      for (final t in SheetSchema.tables) {
        expect(t.headers, containsAll(['id', 'updatedAt', 'deletedAt']));
        expect(t.headers.toSet(), hasLength(t.headers.length), reason: t.title);
      }
    });
  });
}
