/// The TrainWise spreadsheet: the single source of truth for sheet names,
/// named ranges and columns. `docs/sheet-schema.md` describes it for people;
/// change both in the same commit.
library;

enum CellFormat { text, integer, number, date, dateTime, yesNo }

class ColumnSpec {
  final String header;
  final CellFormat format;

  /// Repeats a value from another table so the sheet is readable by a person.
  /// Restoring from the sheet ignores it.
  final bool display;

  const ColumnSpec(this.header, this.format, {this.display = false});
}

class TableSpec {
  final String title;
  final String namedRange;
  final List<ColumnSpec> columns;
  const TableSpec(this.title, this.namedRange, this.columns);

  List<String> get headers => [for (final c in columns) c.header];
}

class SheetSchema {
  SheetSchema._();

  /// App-sheet contract. Raise on a breaking layout change.
  static const int version = 1;

  /// Version of the generated template. Raise on any change and add it to
  /// `docs/template-changelog.md`.
  static const String templateVersion = '1.0.0';

  /// File and folder name in the user's Drive.
  static const String fileName = 'TrainWise';

  static const String startHere = 'Start here';
  static const String appSheet = '_App';
  static const String rangeSchemaVersion = 'App_SchemaVersion';
  static const String rangeTemplateVersion = 'App_TemplateVersion';

  static const _t = CellFormat.text;
  static const _i = CellFormat.integer;
  static const _n = CellFormat.number;
  static const _d = CellFormat.date;
  static const _dt = CellFormat.dateTime;
  static const _b = CellFormat.yesNo;

  /// Every table ends with these.
  static const _sync = [
    ColumnSpec('id', _t),
    ColumnSpec('updatedAt', _dt),
    ColumnSpec('deletedAt', _dt),
  ];

  static const List<TableSpec> tables = [
    TableSpec('Exercises', 'Exercises_Table', [
      ColumnSpec('nameEn', _t),
      ColumnSpec('nameSr', _t),
      ColumnSpec('muscleGroup', _t),
      ColumnSpec('type', _t),
      ColumnSpec('defaultTrainingType', _t),
      ColumnSpec('weightStep', _n),
      ColumnSpec('note', _t),
      ColumnSpec('archived', _b),
      ColumnSpec('catalogId', _t),
      ..._sync,
    ]),
    TableSpec('Routines', 'Routines_Table', [
      ColumnSpec('name', _t),
      ColumnSpec('order', _i),
      ColumnSpec('archived', _b),
      ..._sync,
    ]),
    TableSpec('Routine exercises', 'RoutineExercises_Table', [
      ColumnSpec('routine', _t, display: true),
      ColumnSpec('exercise', _t, display: true),
      ColumnSpec('order', _i),
      ColumnSpec('trainingType', _t),
      ColumnSpec('targetSets', _i),
      ColumnSpec('repsMin', _i),
      ColumnSpec('repsMax', _i),
      ColumnSpec('routineId', _t),
      ColumnSpec('exerciseId', _t),
      ..._sync,
    ]),
    TableSpec('Workouts', 'Workouts_Table', [
      ColumnSpec('routine', _t, display: true),
      ColumnSpec('startedAt', _dt),
      ColumnSpec('finishedAt', _dt),
      ColumnSpec('feeling', _i),
      ColumnSpec('note', _t),
      ColumnSpec('routineId', _t),
      ..._sync,
    ]),
    TableSpec('Workout exercises', 'WorkoutExercises_Table', [
      ColumnSpec('date', _d, display: true),
      ColumnSpec('exercise', _t, display: true),
      ColumnSpec('order', _i),
      ColumnSpec('trainingType', _t),
      ColumnSpec('feeling', _i),
      ColumnSpec('note', _t),
      ColumnSpec('workoutId', _t),
      ColumnSpec('exerciseId', _t),
      ..._sync,
    ]),
    TableSpec('Sets', 'Sets_Table', [
      ColumnSpec('date', _d, display: true),
      ColumnSpec('exercise', _t, display: true),
      ColumnSpec('trainingType', _t, display: true),
      ColumnSpec('order', _i),
      ColumnSpec('kg', _n),
      ColumnSpec('reps', _i),
      ColumnSpec('seconds', _i),
      ColumnSpec('warmup', _b),
      ColumnSpec('done', _b),
      ColumnSpec('workoutExerciseId', _t),
      ..._sync,
    ]),
    TableSpec('Foods', 'Foods_Table', [
      ColumnSpec('name', _t),
      ColumnSpec('state', _t),
      ColumnSpec('baseAmount', _n),
      ColumnSpec('unit', _t),
      ColumnSpec('usualAmount', _n),
      ColumnSpec('pieceGrams', _n),
      ColumnSpec('protein', _n),
      ColumnSpec('kcal', _n),
      ColumnSpec('carbs', _n),
      ColumnSpec('fat', _n),
      ColumnSpec('archived', _b),
      ColumnSpec('fdcId', _i),
      ..._sync,
    ]),
    TableSpec('Meals', 'Meals_Table', [ColumnSpec('name', _t), ..._sync]),
    TableSpec('Meal items', 'MealItems_Table', [
      ColumnSpec('meal', _t, display: true),
      ColumnSpec('food', _t, display: true),
      ColumnSpec('amount', _n),
      ColumnSpec('mealId', _t),
      ColumnSpec('foodId', _t),
      ..._sync,
    ]),
    TableSpec('Food log', 'FoodLog_Table', [
      ColumnSpec('date', _d),
      ColumnSpec('name', _t),
      ColumnSpec('amount', _n),
      ColumnSpec('unit', _t),
      ColumnSpec('protein', _n),
      ColumnSpec('kcal', _n),
      ColumnSpec('carbs', _n),
      ColumnSpec('fat', _n),
      ColumnSpec('foodId', _t),
      ..._sync,
    ]),
    TableSpec('Body log', 'BodyLog_Table', [
      ColumnSpec('date', _d),
      ColumnSpec('metric', _t),
      ColumnSpec('value', _n),
      ..._sync,
    ]),
    TableSpec('Goals', 'Goals_Table', [
      ColumnSpec('type', _t),
      ColumnSpec('exercise', _t, display: true),
      ColumnSpec('trainingType', _t),
      ColumnSpec('target', _n),
      ColumnSpec('targetReps', _i),
      ColumnSpec('direction', _t),
      ColumnSpec('startValue', _n),
      ColumnSpec('startDate', _d),
      ColumnSpec('targetDate', _d),
      ColumnSpec('status', _t),
      ColumnSpec('exerciseId', _t),
      ..._sync,
    ]),
  ];
}
