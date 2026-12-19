import 'package:googleapis/sheets/v4.dart' as sheets;

import 'sheet_schema.dart';

/// Builds the spreadsheet from [SheetSchema] as one request, so it is created
/// either completely or not at all: no half-made sheet can be left behind.
class TemplateService {
  const TemplateService();

  /// English formula and number syntax, whatever the user's language.
  static const locale = 'en_GB';

  /// Sheet ids: 1 = Start here, 2 = _App, tables from 10.
  static const _startId = 1, _appId = 2, _firstTableId = 10;

  static sheets.ColorStyle _hex(int rgb) => sheets.ColorStyle(
    rgbColor: sheets.Color(
      red: (rgb >> 16 & 0xFF) / 255,
      green: (rgb >> 8 & 0xFF) / 255,
      blue: (rgb & 0xFF) / 255,
    ),
  );

  static sheets.NumberFormat? numberFormat(CellFormat f) => switch (f) {
    CellFormat.text => sheets.NumberFormat(type: 'TEXT'),
    CellFormat.integer => sheets.NumberFormat(type: 'NUMBER', pattern: '0'),
    CellFormat.number => sheets.NumberFormat(type: 'NUMBER', pattern: '0.##'),
    CellFormat.date => sheets.NumberFormat(type: 'DATE', pattern: 'yyyy-mm-dd'),
    CellFormat.dateTime => sheets.NumberFormat(
      type: 'DATE_TIME',
      pattern: 'yyyy-mm-dd hh:mm:ss',
    ),
    CellFormat.yesNo => null,
  };

  static sheets.CellData _text(
    String value, {
    bool bold = false,
    int? color,
    int? background,
  }) => sheets.CellData(
    userEnteredValue: sheets.ExtendedValue(stringValue: value),
    userEnteredFormat: sheets.CellFormat(
      wrapStrategy: 'WRAP',
      backgroundColorStyle: background == null ? null : _hex(background),
      textFormat: sheets.TextFormat(
        bold: bold,
        foregroundColorStyle: color == null ? null : _hex(color),
      ),
    ),
  );

  static sheets.Sheet _sheet(
    String title,
    int id,
    int index, {
    required int rows,
    required int columns,
    required List<List<sheets.CellData>> data,
    List<int> widths = const [],
    int frozenRows = 0,
    bool hidden = false,
  }) => sheets.Sheet(
    properties: sheets.SheetProperties(
      title: title,
      sheetId: id,
      index: index,
      hidden: hidden,
      tabColorStyle: _hex(0x4ECDC4),
      gridProperties: sheets.GridProperties(
        rowCount: rows,
        columnCount: columns,
        frozenRowCount: frozenRows,
      ),
    ),
    data: [
      sheets.GridData(
        startRow: 0,
        startColumn: 0,
        rowData: [for (final row in data) sheets.RowData(values: row)],
        columnMetadata: [
          for (final w in widths) sheets.DimensionProperties(pixelSize: w),
        ],
      ),
    ],
  );

  /// The whole spreadsheet, ready for `spreadsheets.create`.
  sheets.Spreadsheet build() {
    const tables = SheetSchema.tables;
    return sheets.Spreadsheet(
      properties: sheets.SpreadsheetProperties(
        title: SheetSchema.fileName,
        locale: locale,
      ),
      namedRanges: namedRanges().values.toList(),
      sheets: [
        _sheet(
          SheetSchema.startHere,
          _startId,
          0,
          rows: 20,
          columns: 2,
          widths: const [620],
          data: [
            for (final (i, line) in const [
              'TrainWise',
              'This spreadsheet is the backup of your TrainWise app. The app '
                  'writes to it in the background.',
              'You can read, chart and copy anything here. Please do not edit '
                  'the tables: the app does not import changes made by hand.',
              'Keep the file name "TrainWise", so the app can find it on a new '
                  'phone.',
              'Built-in foods: U.S. Department of Agriculture, Agricultural '
                  'Research Service, FoodData Central.',
            ].indexed)
              [_text(line, bold: i == 0)],
          ],
        ),
        for (final (i, table) in tables.indexed)
          _sheet(
            table.title,
            _firstTableId + i,
            i + 1,
            rows: 1000,
            columns: table.columns.length,
            frozenRows: 1,
            widths: [
              for (final c in table.columns)
                c.format == CellFormat.text || c.format == CellFormat.dateTime
                    ? 150
                    : 100,
            ],
            data: [
              [
                for (final header in table.headers)
                  _text(
                    header,
                    bold: true,
                    color: 0xFFFFFF,
                    background: 0x1E2432,
                  ),
              ],
            ],
          ),
        _sheet(
          SheetSchema.appSheet,
          _appId,
          tables.length + 1,
          rows: 10,
          columns: 2,
          hidden: true,
          data: [
            [_text('SchemaVersion'), _text('${SheetSchema.version}')],
            [_text('TemplateVersion'), _text(SheetSchema.templateVersion)],
          ],
        ),
      ],
    );
  }

  /// Every named range by name. Table ranges have no last row, so they grow
  /// with the data.
  Map<String, sheets.NamedRange> namedRanges() {
    sheets.NamedRange cell(String name, int row) => sheets.NamedRange(
      name: name,
      range: sheets.GridRange(
        sheetId: _appId,
        startRowIndex: row,
        endRowIndex: row + 1,
        startColumnIndex: 1,
        endColumnIndex: 2,
      ),
    );
    return {
      for (final (i, t) in SheetSchema.tables.indexed)
        t.namedRange: sheets.NamedRange(
          name: t.namedRange,
          range: sheets.GridRange(
            sheetId: _firstTableId + i,
            startRowIndex: 0,
            startColumnIndex: 0,
            endColumnIndex: t.columns.length,
          ),
        ),
      SheetSchema.rangeSchemaVersion: cell(SheetSchema.rangeSchemaVersion, 0),
      SheetSchema.rangeTemplateVersion: cell(
        SheetSchema.rangeTemplateVersion,
        1,
      ),
    };
  }

  /// Number formats for whole columns below the header. Only looks, so they
  /// are applied after creation and may fail.
  List<sheets.Request> formatRequests() => [
    for (final (i, t) in SheetSchema.tables.indexed)
      for (final (c, column) in t.columns.indexed)
        if (numberFormat(column.format) case final format?)
          sheets.Request(
            repeatCell: sheets.RepeatCellRequest(
              range: sheets.GridRange(
                sheetId: _firstTableId + i,
                startRowIndex: 1,
                startColumnIndex: c,
                endColumnIndex: c + 1,
              ),
              cell: sheets.CellData(
                userEnteredFormat: sheets.CellFormat(numberFormat: format),
              ),
              fields: 'userEnteredFormat.numberFormat',
            ),
          ),
  ];
}
