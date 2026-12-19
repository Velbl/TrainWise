import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/training_repository.dart';

import '../support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late TrainingRepository training;
  late ProgressRepository repo;
  var now = DateTime(2026, 1, 5, 18);

  setUp(() {
    db = memoryDatabase();
    now = DateTime(2026, 1, 5, 18);
    training = TrainingRepository(db, clock: () => now);
    repo = ProgressRepository(db, training, clock: () => now);
  });
  tearDown(() => db.close());

  Future<void> train(String? routine, {double kg = 80}) async {
    final id = await training.startWorkout(routineId: routine);
    if (routine == null) {
      await training.addExercise(
        id,
        await training.addFromCatalog(exerciseCatalog.first),
      );
    }
    for (final i in (await training.workout(id))!.items) {
      for (final s in i.sets) {
        await training.updateSet(s.id, SetValues(kg: kg, reps: 5), done: true);
      }
    }
    await training.finishWorkout(id);
    now = now.add(const Duration(days: 1));
  }

  test('a second weight on a day replaces the first', () async {
    await repo.saveBody(now, {BodyMetric.weight: 82});
    await repo.saveBody(now, {BodyMetric.weight: 81.5});
    final row = (await repo.bodyLog(BodyMetric.weight)).single;
    expect((row.value, row.date), (81.5, '2026-01-05'));
    await repo.setBodyDeleted(row.id, deleted: true);
    expect(await repo.bodyLog(), isEmpty);
    await repo.setBodyDeleted(row.id, deleted: false);
    expect(await repo.bodyLog(), hasLength(1));
  });

  test('warm-ups, open and deleted work stay out of the charts', () async {
    await train(null);
    await train(null);
    expect((await repo.data()).sets, hasLength(6));
    await training.deleteWorkout((await training.history()).first.row.id);
    final left = (await training.history()).single.row.id;
    await training.toggleWarmup(
      (await training.workout(left))!.items.single.sets.first.id,
    );
    await training.startWorkout();
    final data = await repo.data();
    expect(data.sets, hasLength(2));
    expect(data.workouts, hasLength(1));
  });

  test('goals show their progress', () async {
    await train(null, kg: 90);
    await repo.saveBody(now, {BodyMetric.weight: 85});
    final bench = (await training.exercises()).single;
    await repo.saveGoal(
      repo
          .newGoal(GoalType.strength)
          .copyWith(
            exerciseId: Value(bench.id),
            target: 100,
            targetReps: const Value(5),
          ),
    );
    await repo.saveGoal(
      repo
          .newGoal(GoalType.bodyWeight)
          .copyWith(target: 80, startValue: const Value(90)),
    );
    await repo.saveGoal(repo.newGoal(GoalType.consistency).copyWith(target: 2));
    final goals = {for (final g in await repo.goals()) g.row.type: g};
    expect(goals[GoalType.strength]!.progress.fraction, closeTo(0.9, 0.001));
    expect(goals[GoalType.strength]!.exercise!.nameEn, 'Bench press');
    expect(goals[GoalType.bodyWeight]!.progress.fraction, 0.5);
    expect(goals[GoalType.consistency]!.progress.fraction, 0.5);
    expect((await repo.home()).perWeek, 2);

    final id = goals[GoalType.bodyWeight]!.row.id;
    await repo.setGoalDeleted(id, deleted: true);
    expect(await repo.goals(), hasLength(2));
    await repo.setGoalDeleted(id, deleted: false);
    expect(await repo.goals(), hasLength(3));
  });

  test('the next routine follows the one done last', () async {
    Future<String?> next() async => (await repo.home()).next?.row.name;
    expect(await next(), isNull);
    final ids = <String>[];
    for (final name in ['A', 'B', 'Empty']) {
      ids.add(await training.createRoutine(name));
    }
    final bench = await training.addFromCatalog(exerciseCatalog.first);
    await training.addRoutineExercise(ids[0], bench);
    await training.addRoutineExercise(ids[1], bench);
    expect(await next(), 'A');
    await train(ids[0]);
    expect(await next(), 'B');
    await train(ids[1]);
    expect(await next(), 'A');
  });

  test('body values and goals are backed up and restored', () async {
    final google = FakeGateway();
    final sheet = (await SheetSetupService(
      google,
    ).ensureSpreadsheet()).spreadsheetId;
    final sync = syncService(db, google);
    await sync.start(sheet);
    final bench = await training.addFromCatalog(exerciseCatalog.first);
    await repo.saveBody(DateTime(2026, 3, 29), {
      BodyMetric.weight: 82.4,
      BodyMetric.waist: 85,
    });
    await repo.saveGoal(
      repo
          .newGoal(GoalType.strength)
          .copyWith(
            exerciseId: Value(bench.id),
            target: 100,
            targetReps: const Value(5),
            targetDate: const Value('2026-12-31'),
            trainingType: const Value(TrainingType.strength),
          ),
    );
    await sync.sync();
    expect(sync.problem, isNull, reason: sync.problemDetail);
    // 29 March 2026 is day 46110 of the sheet, whatever the time zone.
    expect(google.rows('BodyLog_Table').first['date'], 46110);
    expect(google.rows('Goals_Table').single['exercise'], 'Bench press');

    final other = memoryDatabase();
    final restore = syncService(other, google);
    await restore.restore(sheet, () async {});
    List<Object> plain(List<dynamic> rows) => [
      for (final r in rows) (r as dynamic).toJson() as Object,
    ];
    expect(
      plain(await other.select(other.goals).get()),
      plain(await db.select(db.goals).get()),
    );
    expect(
      plain(await other.select(other.bodyLog).get()),
      unorderedEquals(plain(await db.select(db.bodyLog).get())),
    );
    restore.dispose();
    sync.dispose();
    await other.close();
  });

  test('a phase 2 database gets the new tables and keeps its data', () async {
    // Recreate version 2: the current database without the new tables.
    late TwDatabase old;
    final schema = [
      for (final r
          in await db
              .customSelect(
                "SELECT name, sql FROM sqlite_master WHERE sql IS NOT NULL "
                "AND name NOT LIKE 'sqlite_%'",
              )
              .get())
        (r.read<String>('name'), r.read<String>('sql')),
    ];
    const added = [
      'body_log',
      'body_log_date',
      'goals',
      'foods',
      'meals',
      'meal_items',
      'meal_items_meal',
      'food_log',
      'food_log_date',
    ];
    old = TwDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final (name, sql) in schema) {
            if (!added.contains(name)) raw.execute(sql);
          }
          raw
            ..execute(
              "INSERT INTO routines (id, updated_at, name, position) "
              "VALUES ('r1', 1, 'Push', 0)",
            )
            ..execute('PRAGMA user_version = 2');
        },
      ),
    );
    final oldTraining = TrainingRepository(old);
    expect((await oldTraining.routines()).single.row.name, 'Push');
    final progress = ProgressRepository(old, oldTraining);
    await progress.saveBody(now, {BodyMetric.weight: 80});
    expect(await progress.bodyLog(), hasLength(1));
    expect(await progress.goals(), isEmpty);
    final names = {
      for (final r
          in await old.customSelect('SELECT name FROM sqlite_master').get())
        r.read<String>('name'),
    };
    expect(names, containsAll(added));
    await old.close();
  });
}
