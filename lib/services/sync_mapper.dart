import 'package:drift/drift.dart';
import 'package:googleapis/sheets/v4.dart' as sheets;

import '../data/database.dart';
import '../models/progress.dart';
import 'sheet_schema.dart';
import 'template_service.dart';

/// A database table and the sheet it is backed up to.
class SyncTable<T extends SyncColumns, D extends DataClass> {
  final TableSpec spec;
  final TableInfo<T, D> table;
  final Insertable<D> Function(Map<String, dynamic>) _fromJson;
  SyncTable(String range, this.table, this._fromJson)
    : spec = SheetSchema.tables.firstWhere((t) => t.namedRange == range);

  String get entity => table.actualTableName;

  int _column(String header) => spec.headers.indexOf(header);
  int get idColumn => _column('id');
  int get updatedAtColumn => _column('updatedAt');

  Future<List<Map<String, dynamic>>> load(
    TwDatabase db,
    Iterable<String> ids,
  ) async => [
    for (final row in await (db.select(
      table,
    )..where((t) => t.id.isIn(ids))).get())
      row.toJson(),
  ];

  Future<Map<String, int>> versions(TwDatabase db) async {
    final id = table.columnsByName['id']! as GeneratedColumn<String>;
    final at = table.columnsByName['updated_at']! as GeneratedColumn<int>;
    final rows = await (db.selectOnly(table)..addColumns([id, at])).get();
    return {for (final r in rows) r.read(id)!: r.read(at)!};
  }

  Future<void> save(TwDatabase db, Map<String, dynamic> record) =>
      db.upsert(table, _fromJson(record));

  static String _field(String header) =>
      header == 'order' ? 'position' : header;

  /// These two are instants, kept in UTC. Other times are the wall clock where
  /// the workout happened, so a workout never moves to another day.
  static bool _isUtc(String header) =>
      header == 'updatedAt' || header == 'deletedAt';

  /// One sheet row. [display] fills the columns that only people read.
  List<sheets.CellData> toCells(
    Map<String, dynamic> record,
    Map<String, Object?> display,
  ) => [
    for (final c in spec.columns)
      sheets.CellData(
        userEnteredValue: _toCell(
          c,
          c.display ? display[c.header] : record[_field(c.header)],
        ),
        userEnteredFormat: switch (TemplateService.numberFormat(c.format)) {
          null => null,
          final f => sheets.CellFormat(numberFormat: f),
        },
      ),
  ];

  static sheets.ExtendedValue? _toCell(ColumnSpec c, Object? value) =>
      switch (c.format) {
        _ when value == null => null,
        CellFormat.text => sheets.ExtendedValue(stringValue: '$value'),
        CellFormat.yesNo => sheets.ExtendedValue(boolValue: value as bool),
        CellFormat.integer || CellFormat.number => sheets.ExtendedValue(
          numberValue: (value as num).toDouble(),
        ),
        // Calendar dates are stored as text, see [dayKey].
        CellFormat.date when value is String => sheets.ExtendedValue(
          numberValue: toSerial(
            dayFromKey(value).millisecondsSinceEpoch,
            utc: false,
          ),
        ),
        CellFormat.date || CellFormat.dateTime => sheets.ExtendedValue(
          numberValue: toSerial(value as int, utc: _isUtc(c.header)),
        ),
      };

  /// The record in a sheet row, or null when the row isn't a usable record.
  Map<String, dynamic>? fromCells(List<Object?> row) {
    final record = <String, dynamic>{};
    for (final (i, c) in spec.columns.indexed) {
      if (c.display) continue;
      final value = i < row.length && row[i] != '' ? row[i] : null;
      if (value != null && c.format != CellFormat.text) {
        if (c.format == CellFormat.yesNo ? value is! bool : value is! num) {
          return null;
        }
      }
      record[_field(c.header)] = switch (c.format) {
        CellFormat.text =>
          value?.toString() ?? (c.header == 'note' ? '' : null),
        CellFormat.yesNo => value ?? false,
        CellFormat.integer => (value as num?)?.round(),
        CellFormat.number => (value as num?)?.toDouble(),
        CellFormat.date =>
          value == null
              ? null
              : dayKey(
                  DateTime.fromMillisecondsSinceEpoch(
                    fromSerial(value as num, utc: false),
                  ),
                ),
        CellFormat.dateTime =>
          value == null
              ? null
              : fromSerial(value as num, utc: _isUtc(c.header)),
      };
    }
    if (record['id'] == null || record['updatedAt'] == null) return null;
    try {
      _fromJson(record);
      return record;
    } catch (_) {
      return null;
    }
  }
}

const _dayMs = 86400000;

/// Days from 30 December 1899, the sheet's day 0, to 1 January 1970.
const _epochDay = 25569;

/// Milliseconds since the epoch as the sheet's day number.
double toSerial(int ms, {required bool utc}) {
  var wall = ms;
  if (!utc) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    wall = DateTime.utc(
      d.year,
      d.month,
      d.day,
      d.hour,
      d.minute,
      d.second,
      d.millisecond,
    ).millisecondsSinceEpoch;
  }
  return wall / _dayMs + _epochDay;
}

int fromSerial(num serial, {required bool utc}) {
  final ms = ((serial - _epochDay) * _dayMs).round();
  if (utc) return ms;
  final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  return DateTime(
    d.year,
    d.month,
    d.day,
    d.hour,
    d.minute,
    d.second,
    d.millisecond,
  ).millisecondsSinceEpoch;
}

/// Every synced table.
List<SyncTable> syncTables(TwDatabase db) => [
  SyncTable<$ExercisesTable, ExerciseRow>(
    'Exercises_Table',
    db.exercises,
    ExerciseRow.fromJson,
  ),
  SyncTable<$RoutinesTable, RoutineRow>(
    'Routines_Table',
    db.routines,
    RoutineRow.fromJson,
  ),
  SyncTable<$RoutineExercisesTable, RoutineExerciseRow>(
    'RoutineExercises_Table',
    db.routineExercises,
    RoutineExerciseRow.fromJson,
  ),
  SyncTable<$WorkoutsTable, WorkoutRow>(
    'Workouts_Table',
    db.workouts,
    WorkoutRow.fromJson,
  ),
  SyncTable<$WorkoutExercisesTable, WorkoutExerciseRow>(
    'WorkoutExercises_Table',
    db.workoutExercises,
    WorkoutExerciseRow.fromJson,
  ),
  SyncTable<$SetsTable, SetRow>('Sets_Table', db.sets, SetRow.fromJson),
  SyncTable<$BodyLogTable, BodyRow>(
    'BodyLog_Table',
    db.bodyLog,
    BodyRow.fromJson,
  ),
  SyncTable<$GoalsTable, GoalRow>('Goals_Table', db.goals, GoalRow.fromJson),
  SyncTable<$FoodsTable, FoodRow>('Foods_Table', db.foods, FoodRow.fromJson),
  SyncTable<$MealsTable, MealRow>('Meals_Table', db.meals, MealRow.fromJson),
  SyncTable<$MealItemsTable, MealItemRow>(
    'MealItems_Table',
    db.mealItems,
    MealItemRow.fromJson,
  ),
  SyncTable<$FoodLogTable, FoodLogRow>(
    'FoodLog_Table',
    db.foodLog,
    FoodLogRow.fromJson,
  ),
];

/// Names and dates for the columns that only people read.
class DisplayValues {
  final Map<String, String?> _exercises, _routines, _foods, _meals;
  final Map<String, WorkoutExerciseRow> _items;
  final Map<String, DateTime> _dates;
  DisplayValues._(
    this._exercises,
    this._routines,
    this._foods,
    this._meals,
    this._items,
    this._dates,
  );

  static Future<DisplayValues> load(
    TwDatabase db,
    Iterable<Map<String, dynamic>> records,
  ) async {
    Set<String> ids(String field) => {
      for (final r in records)
        if (r[field] case final String id) id,
    };
    final items = await (db.select(
      db.workoutExercises,
    )..where((t) => t.id.isIn(ids('workoutExerciseId')))).get();
    final workoutIds = ids('workoutId')..addAll(items.map((i) => i.workoutId));
    final workouts = await (db.select(
      db.workouts,
    )..where((t) => t.id.isIn(workoutIds))).get();
    return DisplayValues._(
      {
        for (final e in await db.select(db.exercises).get())
          e.id: e.nameEn ?? e.nameSr,
      },
      {for (final r in await db.select(db.routines).get()) r.id: r.name},
      {for (final f in await db.select(db.foods).get()) f.id: f.name},
      {for (final m in await db.select(db.meals).get()) m.id: m.name},
      {for (final i in items) i.id: i},
      {for (final w in workouts) w.id: w.startedAt},
    );
  }

  Map<String, Object?> of(Map<String, dynamic> r) {
    final item = _items[r['workoutExerciseId']];
    return {
      'routine': _routines[r['routineId']],
      'exercise': _exercises[item?.exerciseId ?? r['exerciseId']],
      'food': _foods[r['foodId']],
      'meal': _meals[r['mealId']],
      'trainingType': item?.trainingType.name,
      'date': _dates[item?.workoutId ?? r['workoutId']]?.let(
        (d) => DateTime(d.year, d.month, d.day).millisecondsSinceEpoch,
      ),
    };
  }
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
