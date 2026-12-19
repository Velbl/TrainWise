import 'package:drift/drift.dart';

import '../models/food.dart';
import '../models/progress.dart';
import '../models/training.dart';

part 'database.g.dart';

/// App settings and the signed-in session, as key/value pairs. Kept here and
/// not in browser localStorage, which is shared with FinWise.
@DataClassName('MetaRow')
class Meta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Test records of the Device check page. Never synced.
class DeviceChecks extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Columns of every record that is synced to the sheet.
mixin SyncColumns on Table {
  /// UUID, so a retry or a second device never creates a duplicate.
  TextColumn get id => text()();

  /// Milliseconds since the epoch; the latest wins between devices.
  IntColumn get updatedAt => integer()();

  /// Set instead of removing the row, so that the deletion is synced too.
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExerciseRow')
class Exercises extends Table with SyncColumns {
  TextColumn get catalogId => text().nullable()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get nameSr => text().nullable()();
  TextColumn get muscleGroup => textEnum<MuscleGroup>()();
  TextColumn get type => textEnum<ExerciseType>()();
  TextColumn get defaultTrainingType => textEnum<TrainingType>()();
  RealColumn get weightStep => real().withDefault(const Constant(2.5))();
  TextColumn get note => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('RoutineRow')
class Routines extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get position => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('RoutineExerciseRow')
@TableIndex(name: 'routine_exercises_routine', columns: {#routineId})
class RoutineExercises extends Table with SyncColumns {
  TextColumn get routineId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get position => integer()();
  TextColumn get trainingType => textEnum<TrainingType>()();
  IntColumn get targetSets => integer()();
  IntColumn get repsMin => integer().nullable()();
  IntColumn get repsMax => integer().nullable()();
}

/// [finishedAt] is null for the one workout in progress.
@DataClassName('WorkoutRow')
class Workouts extends Table with SyncColumns {
  TextColumn get routineId => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  IntColumn get feeling => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

@DataClassName('WorkoutExerciseRow')
@TableIndex(name: 'workout_exercises_workout', columns: {#workoutId})
@TableIndex(name: 'workout_exercises_exercise', columns: {#exerciseId})
class WorkoutExercises extends Table with SyncColumns {
  TextColumn get workoutId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get position => integer()();
  TextColumn get trainingType => textEnum<TrainingType>()();
  IntColumn get feeling => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// [kg] is the added weight for bodyweight exercises.
@DataClassName('SetRow')
@TableIndex(name: 'sets_workout_exercise', columns: {#workoutExerciseId})
class Sets extends Table with SyncColumns {
  TextColumn get workoutExerciseId => text()();
  IntColumn get position => integer()();
  RealColumn get kg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  BoolColumn get warmup => boolean().withDefault(const Constant(false))();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
}

/// One measurement of one day.
@DataClassName('BodyRow')
@TableIndex(name: 'body_log_date', columns: {#metric, #date})
class BodyLog extends Table with SyncColumns {
  /// Calendar date, see [dayKey].
  TextColumn get date => text()();
  TextColumn get metric => textEnum<BodyMetric>()();
  RealColumn get value => real()();
}

/// [target] is kg, workouts a week for [GoalType.consistency], or grams of
/// protein or kcal a day.
@DataClassName('GoalRow')
class Goals extends Table with SyncColumns {
  TextColumn get type => textEnum<GoalType>()();
  TextColumn get exerciseId => text().nullable()();
  TextColumn get trainingType => textEnum<TrainingType>().nullable()();
  RealColumn get target => real()();
  IntColumn get targetReps => integer().nullable()();
  TextColumn get direction => textEnum<GoalDirection>()();
  RealColumn get startValue => real().nullable()();

  /// Calendar dates, see [dayKey].
  TextColumn get startDate => text()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get status => textEnum<GoalStatus>()();
}

/// One of the user's foods. [protein] and the others are per [baseAmount].
@DataClassName('FoodRow')
class Foods extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get state => textEnum<FoodState>().nullable()();
  RealColumn get baseAmount => real()();
  TextColumn get unit => textEnum<FoodUnit>()();
  RealColumn get usualAmount => real()();

  /// Weight of one piece, for foods in grams that can be counted too.
  RealColumn get pieceGrams => real().nullable()();
  RealColumn get protein => real()();
  RealColumn get kcal => real()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fat => real().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// The built-in food it came from.
  IntColumn get fdcId => integer().nullable()();
}

@DataClassName('MealRow')
class Meals extends Table with SyncColumns {
  TextColumn get name => text()();
}

/// [amount] is in the food's own unit.
@DataClassName('MealItemRow')
@TableIndex(name: 'meal_items_meal', columns: {#mealId})
class MealItems extends Table with SyncColumns {
  TextColumn get mealId => text()();
  TextColumn get foodId => text()();
  RealColumn get amount => real()();
}

/// Something eaten, with its own copy of the numbers. Null means not known.
@DataClassName('FoodLogRow')
@TableIndex(name: 'food_log_date', columns: {#date})
class FoodLog extends Table with SyncColumns {
  /// Calendar date, see [dayKey].
  TextColumn get date => text()();
  TextColumn get name => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get unit => textEnum<FoodUnit>().nullable()();
  RealColumn get protein => real().nullable()();
  RealColumn get kcal => real().nullable()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fat => real().nullable()();
  TextColumn get foodId => text().nullable()();
}

/// Records waiting to be written to the sheet. Every change gives a record a
/// new [rev], so a change made while an older one is being sent stays queued.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get rev => integer().autoIncrement()();

  /// SQL name of the record's table.
  TextColumn get entity => text()();
  TextColumn get recordId => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {entity, recordId},
  ];
}

/// The local database: the source of everything the UI shows.
///
/// A schema change raises [schemaVersion] and adds a migration. Never drop or
/// recreate a table that holds user data.
@DriftDatabase(
  tables: [
    Meta,
    DeviceChecks,
    Exercises,
    Routines,
    RoutineExercises,
    Workouts,
    WorkoutExercises,
    Sets,
    BodyLog,
    Goals,
    Foods,
    Meals,
    MealItems,
    FoodLog,
    Outbox,
  ],
)
class TwDatabase extends _$TwDatabase {
  TwDatabase(super.e);

  /// Stores the complete [row]. Drift's own upsert leaves out null values, so
  /// a cleared field or an undone deletion would silently stay as it was.
  Future<void> upsert<T extends Table, D>(
    TableInfo<T, D> table,
    Insertable<D> row,
  ) =>
      into(table)
          .insertOnConflictUpdate(RawValuesInsertable(row.toColumns(false)));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        for (final table in <TableInfo<Table, dynamic>>[
          exercises,
          routines,
          routineExercises,
          workouts,
          workoutExercises,
          sets,
          outbox,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          routineExercisesRoutine,
          workoutExercisesWorkout,
          workoutExercisesExercise,
          setsWorkoutExercise,
        ]) {
          await m.createIndex(index);
        }
      }
      if (from < 3) {
        await m.createTable(bodyLog);
        await m.createTable(goals);
        await m.createIndex(bodyLogDate);
      }
      if (from < 4) {
        await m.createTable(foods);
        await m.createTable(meals);
        await m.createTable(mealItems);
        await m.createTable(foodLog);
        await m.createIndex(mealItemsMeal);
        await m.createIndex(foodLogDate);
      }
    },
  );
}
