import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/services/training_repository.dart';
import 'package:trainwise/utils/strength.dart';

import '../support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late TrainingRepository repo;
  late DateTime now;

  setUp(() {
    db = memoryDatabase();
    now = DateTime(2026, 1, 5, 18);
    repo = TrainingRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<ExerciseRow> exercise(String name) =>
      repo.addFromCatalog(CatalogExercise.byName(name)!);

  Future<WorkoutView> active() async =>
      (await repo.workout((await repo.activeWorkout())!.id))!;

  /// Logs a finished workout with one exercise and moves on two days.
  Future<String> logged(
    ExerciseRow e,
    List<(double, int)> sets, {
    TrainingType type = TrainingType.hypertrophy,
    String? routineId,
  }) async {
    final id = await repo.startWorkout(routineId: routineId);
    final items = (await active()).items;
    final item = items.isEmpty
        ? await repo.addExercise(id, e)
        : items.first.row.id;
    await repo.setTrainingType(item, type);
    while ((await active()).items.first.sets.length < sets.length) {
      await repo.addSet(item);
    }
    for (final (i, (kg, reps)) in sets.indexed) {
      now = now.add(const Duration(minutes: 3));
      await repo.updateSet(
        (await active()).items.first.sets[i].id,
        SetValues(kg: kg, reps: reps),
        done: true,
      );
    }
    await repo.finishWorkout(id);
    now = now.add(const Duration(days: 2));
    return id;
  }

  List<(double?, int?)> numbers(Iterable<SetRow> sets) => [
    for (final s in sets) (s.kg, s.reps),
  ];

  test('phase 1 data survives the update to the new database', () async {
    final old = TwDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw.execute('''
          CREATE TABLE meta ("key" TEXT NOT NULL, value TEXT NOT NULL, PRIMARY KEY ("key"));
          CREATE TABLE device_checks (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, created_at INTEGER NOT NULL);
          INSERT INTO meta VALUES ('session.email', 'a@example.com');
          INSERT INTO device_checks (created_at) VALUES (1767000000);
          PRAGMA user_version = 1;
        '''),
      ),
    );
    expect((await old.select(old.meta).get()).single.value, 'a@example.com');
    expect(await old.select(old.deviceChecks).get(), hasLength(1));
    final migrated = TrainingRepository(old);
    await migrated.addFromCatalog(exerciseCatalog.first);
    expect(await migrated.exercises(), hasLength(1));
    expect(await old.select(old.outbox).get(), hasLength(1));
    // The indexes exist too, as in a new database.
    Future<Set<String>> indexes(TwDatabase d) async => {
      for (final r
          in await d
              .customSelect("SELECT name FROM sqlite_master WHERE type='index'")
              .get())
        r.read<String>('name'),
    };
    expect(await indexes(old), await indexes(db));
    await old.close();
  });

  test('an exercise from the list has both names and is added once', () async {
    final dips = await exercise('Dips');
    expect(dips.name('en'), 'Dips');
    expect(dips.name('sr'), 'Propadanja');
    expect((await exercise('Propadanja')).id, dips.id);
    final own = repo.newExercise('Moja vežba', 'sr');
    await repo.saveExercise(own);
    expect(own.name('en'), 'Moja vežba');
  });

  test('a new exercise gets sets with the suggested reps', () async {
    final id = await repo.startWorkout();
    await repo.addExercise(id, await exercise('Bench press'));
    expect(numbers((await active()).items.single.sets), [
      (null, 8),
      (null, 8),
      (null, 8),
    ]);
  });

  test('a routine is pre-filled with last time, set by set', () async {
    final bench = await exercise('Bench press');
    final routine = await repo.createRoutine('Push');
    await repo.addRoutineExercise(routine, bench);
    await logged(bench, [(80, 8), (80, 7), (77.5, 8)], routineId: routine);

    await repo.startWorkout(routineId: routine);
    final item = (await active()).items.single;
    expect(numbers(item.sets), [(80, 8), (80, 7), (77.5, 8)]);
    expect(item.doneSets, 0);
    expect(item.last!.sets.length, 3);
    expect((await active()).routineName, 'Push');
  });

  test('last time means the same training type, else any, labeled', () async {
    final bench = await exercise('Bench press');
    await logged(bench, [(90, 5)], type: TrainingType.strength);
    await logged(bench, [(80, 8)]);
    final id = await repo.startWorkout();
    final item = await repo.addExercise(id, bench);
    expect((await active()).items.single.last!.sets.single.kg, 80);

    await repo.setTrainingType(item, TrainingType.strength);
    var view = (await active()).items.single;
    expect(view.last!.type, TrainingType.strength);
    expect(view.sets.first.kg, 90);

    await repo.setTrainingType(item, TrainingType.endurance);
    view = (await active()).items.single;
    expect(view.last!.type, TrainingType.hypertrophy);
  });

  test('changing the type keeps the sets already done', () async {
    final bench = await exercise('Bench press');
    await logged(bench, [(90, 5), (90, 4)], type: TrainingType.strength);
    final id = await repo.startWorkout();
    final item = await repo.addExercise(id, bench);
    await repo.updateSet(
      (await active()).items.single.sets.first.id,
      const SetValues(kg: 60, reps: 10),
      done: true,
    );
    await repo.setTrainingType(item, TrainingType.strength);
    expect(numbers((await active()).items.single.sets), [(60, 10), (90, 4)]);
  });

  test('a new weight carries over to the open sets after it', () async {
    final bench = await exercise('Bench press');
    await logged(bench, [(80, 8), (80, 8), (80, 8), (70, 8)]);
    final id = await repo.startWorkout();
    await repo.addExercise(id, bench);
    final sets = (await active()).items.single.sets;
    await repo.updateSet(sets[1].id, const SetValues(kg: 82.5, reps: 8));
    expect(numbers((await active()).items.single.sets), [
      (80, 8),
      (82.5, 8),
      (82.5, 8),
      (70, 8),
    ]);
  });

  test('starting again returns to the workout in progress', () async {
    final id = await repo.startWorkout();
    expect(await repo.startWorkout(), id);
    expect(await repo.startWorkout(copyOf: id), id);
  });

  test('a past workout can be repeated', () async {
    final id = await logged(await exercise('Bench press'), [(80, 8), (75, 9)]);
    await repo.startWorkout(copyOf: id);
    final view = await active();
    expect(numbers(view.items.single.sets), [(80, 8), (75, 9)]);
    expect(view.doneSets, 0);
  });

  test('swapping keeps what was done with the old exercise', () async {
    final id = await repo.startWorkout();
    final a = await repo.addExercise(id, await exercise('Bench press'));
    await repo.addExercise(id, await exercise('Lateral raise'));
    await repo.setDone((await active()).items.first.sets.first.id, done: true);
    await repo.swapExercise(a, await exercise('Dips'));
    final items = (await active()).items;
    expect(items.map((i) => i.exercise.nameEn), [
      'Bench press',
      'Dips',
      'Lateral raise',
    ]);
    expect(items[0].sets.length, 1);
    expect(items[1].sets.length, 2);
    // Without done sets the old one just goes.
    await repo.swapExercise(items[1].row.id, await exercise('Push-ups'));
    expect((await active()).items.map((i) => i.exercise.nameEn), [
      'Bench press',
      'Push-ups',
      'Lateral raise',
    ]);
  });

  test('removed sets, exercises and workouts come back with undo', () async {
    final bench = await exercise('Bench press');
    final id = await logged(bench, [(80, 8), (80, 7), (80, 6)]);
    var item = (await repo.workout(id))!.items.single;
    await repo.deleteSet(item.sets[0].id);
    now = now.add(const Duration(seconds: 1));
    await repo.removeExercise(item.row.id);
    expect((await repo.workout(id))!.items, isEmpty);
    await repo.undoRemoveExercise(item.row.id);
    // The set deleted before stays deleted.
    expect((await repo.workout(id))!.items.single.sets.length, 2);
    await repo.undoDeleteSet(item.sets[0].id);
    await repo.deleteWorkout(id);
    expect(await repo.history(), isEmpty);
    await repo.undoDeleteWorkout(id);
    item = (await repo.workout(id))!.items.single;
    expect(numbers(item.sets), [(80, 8), (80, 7), (80, 6)]);
  });

  test('a rating and a note can be cleared again', () async {
    final id = await logged(await exercise('Bench press'), [(80, 8)]);
    await repo.setWorkoutNote(id, feeling: 4, note: 'x');
    await repo.setWorkoutNote(id);
    final row = (await repo.workout(id))!.row;
    expect((row.feeling, row.note), (null, ''));
  });

  group('finishing', () {
    test('sums up, finds records, drops what was not done', () async {
      final bench = await exercise('Bench press');
      await logged(bench, [(80, 8)]);
      final id = await repo.startWorkout();
      await repo.addExercise(id, bench);
      final idle = await repo.addExercise(id, await exercise('Plank'));
      final sets = (await active()).items.first.sets;
      now = now.add(const Duration(minutes: 40));
      await repo.updateSet(
        sets.first.id,
        const SetValues(kg: 85, reps: 8),
        done: true,
      );
      final summary = await repo.finishSummary(id);
      expect(summary.duration, const Duration(minutes: 40));
      expect(summary.sets, 1);
      expect(summary.volume, 680);
      expect(summary.records.single.$2.kind, RecordKind.oneRepMax);
      expect(summary.routineChanged, isFalse);

      await repo.finishWorkout(id);
      expect(await repo.activeWorkout(), isNull);
      final view = (await repo.workout(id))!;
      expect(view.items.single.sets.length, 1);
      expect(view.items.any((i) => i.row.id == idle), isFalse);
      // Looking at it later says the same.
      expect((await repo.finishSummary(id)).records, hasLength(1));
    });

    test('a forgotten workout ends at its last set', () async {
      final bench = await exercise('Bench press');
      final id = await repo.startWorkout();
      await repo.addExercise(id, bench);
      now = now.add(const Duration(minutes: 30));
      await repo.setDone(
        (await active()).items.single.sets.first.id,
        done: true,
      );
      now = now.add(const Duration(hours: 20));
      await repo.finishWorkout(id);
      final row = (await repo.workout(id))!.row;
      expect(
        row.finishedAt!.difference(row.startedAt),
        const Duration(minutes: 30),
      );
    });

    test('the routine changes only when asked', () async {
      final bench = await exercise('Bench press');
      final dips = await exercise('Dips');
      final routine = await repo.createRoutine('Push');
      await repo.addRoutineExercise(routine, bench);
      await repo.addRoutineExercise(routine, await exercise('Plank'));
      var items = (await repo.routines()).single.items;
      await repo.saveRoutineExercise(
        items.first.row.copyWith(
          repsMin: const Value(6),
          repsMax: const Value(8),
        ),
      );
      Future<String> train() async {
        final id = await repo.startWorkout(routineId: routine);
        await repo.swapExercise((await active()).items[1].row.id, dips);
        for (final i in (await active()).items) {
          for (final s in i.sets) {
            await repo.setDone(s.id, done: true);
          }
        }
        now = now.add(const Duration(days: 1));
        return id;
      }

      final first = await train();
      expect((await repo.finishSummary(first)).routineChanged, isTrue);
      await repo.finishWorkout(first);
      items = (await repo.routines()).single.items;
      expect(items.map((i) => i.exercise.nameEn), ['Bench press', 'Plank']);

      await repo.finishWorkout(await train(), updateRoutine: true);
      final view = (await repo.routines()).single;
      expect(view.items.map((i) => i.exercise.nameEn), ['Bench press', 'Dips']);
      expect(view.items.first.row.repsMax, 8);
      expect(view.lastDone, isNotNull);
    });
  });

  test('stopping early is not a change to the routine', () async {
    final routine = await repo.createRoutine('Push');
    await repo.addRoutineExercise(routine, await exercise('Bench press'));
    await repo.addRoutineExercise(routine, await exercise('Dips'));
    final id = await repo.startWorkout(routineId: routine);
    await repo.setDone((await active()).items.first.sets.first.id, done: true);
    expect((await repo.finishSummary(id)).routineChanged, isFalse);
    await repo.finishWorkout(id, updateRoutine: true);
    final items = (await repo.routines()).single.items;
    expect(items.map((i) => i.row.targetSets), [3, 3]);
  });

  test('history lists finished workouts, newest first', () async {
    final bench = await exercise('Bench press');
    await logged(bench, [(80, 8)]);
    final second = await logged(bench, [(80, 8), (80, 8)]);
    await repo.startWorkout();
    final history = await repo.history();
    expect(history.map((h) => h.sets), [2, 1]);
    expect(history.first.row.id, second);
    expect(history.first.volume, 1280);
  });

  test('suggested reps can be changed', () async {
    await repo.setRepRange(TrainingType.strength, const RepRange(1, 5));
    await repo.setRepRange(TrainingType.endurance, const RepRange(15, null));
    final ranges = await repo.repRanges();
    expect(ranges[TrainingType.strength]!.label, '1–5');
    expect(ranges[TrainingType.endurance]!.label, '15+');
    expect(ranges[TrainingType.hypertrophy]!.label, '8–12');
  });

  test('a clock set back does not make a change look older', () async {
    final bench = await exercise('Bench press');
    final before = (await repo.exercises()).single.updatedAt;
    now = now.subtract(const Duration(days: 1));
    await repo.saveExercise(bench.copyWith(note: 'x', updatedAt: before));
    expect((await repo.exercises()).single.updatedAt, greaterThan(before));
  });
}
