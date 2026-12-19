import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/sync_mapper.dart';
import 'package:trainwise/services/sync_service.dart';
import 'package:trainwise/services/training_repository.dart';

import '../support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late TrainingRepository repo;
  late FakeGateway google;
  late SyncService sync;
  late String sheet;

  setUp(() async {
    db = memoryDatabase();
    repo = TrainingRepository(db);
    google = FakeGateway();
    sheet = (await SheetSetupService(google).ensureSpreadsheet()).spreadsheetId;
    sync = syncService(db, google);
    await sync.start(sheet);
  });
  tearDown(() async {
    sync.dispose();
    await db.close();
  });

  /// A finished workout with one done set.
  Future<String> train([double kg = 80]) async {
    final bench = await repo.addFromCatalog(exerciseCatalog.first);
    final id = await repo.startWorkout();
    await repo.addExercise(id, bench);
    await repo.updateSet(
      (await repo.workout(id))!.items.single.sets.first.id,
      SetValues(kg: kg, reps: 8),
      done: true,
    );
    await repo.finishWorkout(id);
    return id;
  }

  /// Everything that is backed up: planned sets that were dropped never are.
  Future<Object> contents(TwDatabase d) async => {
    for (final t in syncTables(d))
      t.entity: {
        for (final r in await t.load(d, (await t.versions(d)).keys))
          if (r['deletedAt'] == null) r['id']: r,
      },
  };

  test('everything reaches the sheet, readable for a person', () async {
    await train();
    await sync.sync();
    expect(sync.problem, isNull, reason: sync.problemDetail);
    expect(sync.pending, 0);
    expect(sync.lastSuccess, isNotNull);
    final set = google.rows('Sets_Table').single;
    expect(set['exercise'], 'Bench press');
    expect(set['kg'], 80);
    expect(set['done'], true);
    expect(set['trainingType'], 'hypertrophy');
    expect(set['date'], (set['date']! as double).roundToDouble());
    expect(google.rows('Workouts_Table'), hasLength(1));
  });

  test('planned sets and deletions of unsent records stay out', () async {
    final id = await repo.startWorkout();
    await repo.addExercise(
      id,
      await repo.addFromCatalog(exerciseCatalog.first),
    );
    await repo.deleteWorkout(id);
    await sync.sync();
    expect(google.rows('Sets_Table'), isEmpty);
    expect(google.rows('Workouts_Table'), isEmpty);
    expect(google.rows('Exercises_Table'), hasLength(1));
    expect(sync.pending, 0);
  });

  test('a change or deletion updates the same row', () async {
    final id = await train();
    await sync.sync();
    final set = (await repo.workout(id))!.items.single.sets.single;
    await repo.updateSet(set.id, const SetValues(kg: 90, reps: 5));
    await sync.sync();
    expect(google.rows('Sets_Table').single['kg'], 90);
    await repo.deleteWorkout(id);
    await sync.sync();
    expect(google.rows('Sets_Table').single['deletedAt'], isA<double>());
  });

  test('a lost answer does not create duplicates', () async {
    await train();
    google.loseAnswers = true;
    await sync.sync();
    expect(sync.problem, SyncProblem.unreachable);
    expect(await db.select(db.outbox).get(), isNotEmpty);
    google.loseAnswers = false;
    await sync.sync();
    expect(sync.pending, 0);
    expect(google.rows('Sets_Table'), hasLength(1));
    expect(google.rows('Exercises_Table'), hasLength(1));
  });

  test('a failed read sends nothing and keeps everything waiting', () async {
    await train();
    final waiting = (await db.select(db.outbox).get()).length;
    google.failing.add('readRanges');
    await sync.sync();
    expect(sync.problem, SyncProblem.unreachable);
    expect(google.rows('Sets_Table'), isEmpty);
    expect(await db.select(db.outbox).get(), hasLength(waiting));
  });

  test('a change made while sending is sent too', () async {
    final id = await train();
    final set = (await repo.workout(id))!.items.single.sets.single;
    google.duringWrite = () async {
      google.duringWrite = null;
      await repo.updateSet(set.id, const SetValues(kg: 100, reps: 1));
    };
    await sync.sync();
    expect(sync.pending, 0);
    expect(google.rows('Sets_Table').single['kg'], 100);
  });

  test('more than one batch', () async {
    for (final e in exerciseCatalog) {
      await repo.addFromCatalog(e);
    }
    final routine = await repo.createRoutine('All');
    for (var i = 0; i < 5; i++) {
      for (final e in await repo.exercises()) {
        await repo.addRoutineExercise(routine, e);
      }
    }
    await sync.sync();
    expect(sync.pending, 0);
    expect(
      google.rows('RoutineExercises_Table'),
      hasLength(exerciseCatalog.length * 5),
    );
  });

  test('a new device gets back exactly the same data', () async {
    final routine = await repo.createRoutine('=SUM(1)');
    await repo.addRoutineExercise(
      routine,
      await repo.addFromCatalog(CatalogExercise.byName('Dips')!),
    );
    final id = await train(82.25);
    await repo.setWorkoutNote(id, feeling: 4, note: 'Dobro, "jako"');
    await sync.sync();

    final other = memoryDatabase();
    final restore = syncService(other, google);
    var saved = false;
    await restore.restore(sheet, () async => saved = true);
    expect(saved, isTrue);
    expect(await contents(other), await contents(db));
    expect(await other.select(other.outbox).get(), isEmpty);
    final view = await TrainingRepository(other).workout(id);
    expect(view!.items.single.sets.single.kg, 82.25);
    expect(view.row.note, 'Dobro, "jako"');
    restore.dispose();
    await other.close();
  });

  test('a restore that fails leaves nothing behind', () async {
    await train();
    await sync.sync();
    final other = memoryDatabase();
    final restore = syncService(other, google);
    await expectLater(
      restore.restore(sheet, () async => throw StateError('no space')),
      throwsStateError,
    );
    expect(await other.select(other.exercises).get(), isEmpty);
    restore.dispose();
    await other.close();
  });

  test('between two devices the latest change wins', () async {
    final id = await train();
    await sync.sync();
    final set = (await repo.workout(id))!.items.single.sets.single;

    final otherDb = memoryDatabase();
    final other = syncService(otherDb, google);
    final otherRepo = TrainingRepository(
      otherDb,
      clock: () => DateTime.now().add(const Duration(minutes: 5)),
    );
    await other.restore(sheet, () async {});
    await other.start(sheet);
    await otherRepo.updateSet(set.id, const SetValues(kg: 95, reps: 5));
    await other.sync();

    await repo.updateSet(set.id, const SetValues(kg: 70, reps: 5));
    await sync.sync();
    expect(google.rows('Sets_Table').single['kg'], 95);
    expect((await repo.workout(id))!.items.single.sets.single.kg, 95);
    expect(sync.pending, 0);
    other.dispose();
    await otherDb.close();
  });

  test('an undone deletion reaches the other device', () async {
    final id = await train();
    await repo.deleteWorkout(id);
    await repo.undoDeleteWorkout(id);
    await sync.sync();
    final otherDb = memoryDatabase();
    final other = syncService(otherDb, google);
    final otherRepo = TrainingRepository(otherDb);
    await other.restore(sheet, () async {});
    await other.start(sheet);
    await repo.deleteWorkout(id);
    await sync.sync();
    await other.sync(pull: true);
    expect(await otherRepo.history(), isEmpty);
    await repo.undoDeleteWorkout(id);
    await sync.sync();
    await other.sync(pull: true);
    expect((await otherRepo.history()).single.sets, 1);
    other.dispose();
    await otherDb.close();
  });

  test('unreadable rows are skipped, the rest is restored', () async {
    await train();
    await sync.sync();
    google.tables[10]!.add(List.filled(12, 'x'));
    final other = memoryDatabase();
    final restore = syncService(other, google);
    await restore.restore(sheet, () async {});
    expect(await other.select(other.exercises).get(), hasLength(1));
    restore.dispose();
    await other.close();
  });

  test('a refused token is renewed once, without asking', () async {
    await train();
    google.expiredAnswers = 1;
    await sync.sync();
    expect(google.calls, contains('dropToken'));
    expect(sync.problem, isNull);
    google.expiredAnswers = 99;
    await sync.sync(pull: true);
    expect(sync.problem, SyncProblem.signInNeeded);
  });

  test('an expired sign-in asks only when something waits', () async {
    google.signInExpired = true;
    await sync.sync();
    expect(sync.problem, SyncProblem.signInNeeded);
    expect(sync.needsAttention, isFalse);
    await train();
    await pumpEventQueue();
    await sync.sync();
    expect(sync.needsAttention, isTrue);
  });

  test('a deleted sheet is replaced with everything on the device', () async {
    await train();
    await sync.sync();
    google
      ..usable = false
      ..tables.clear();
    await sync.start(sheet);
    await sync.sync();
    expect(sync.problem, SyncProblem.sheetMissing);
    google.usable = true;
    await sync.queueEverything();
    await sync.sync();
    expect(google.rows('Sets_Table'), hasLength(1));
    expect(google.rows('Exercises_Table'), hasLength(1));
  });

  test('changing the sheet during a backup fills the new one', () async {
    await train();
    google.duringWrite = () async {
      google.duringWrite = null;
      google.tables.clear();
      await sync.queueEverything();
      await sync.start(sheet);
      google.files['other'] = google.files[sheet]!;
      await sync.start('other');
      unawaited(sync.sync());
    };
    await sync.sync();
    expect(sync.pending, 0);
    expect(sync.problem, isNull);
    expect(await db.select(db.outbox).get(), isEmpty);
    expect(google.rows('Sets_Table'), hasLength(1));
  });

  test('after signing out nothing is sent', () async {
    await train();
    google.duringWrite = () async => sync.stop();
    await sync.sync();
    google.calls.clear();
    await sync.sync();
    expect(google.calls, isEmpty);
    expect(sync.pending, 0);
  });

  test('times keep their milliseconds and local hour', () {
    final at = DateTime(2026, 7, 1, 23, 59, 59, 7).millisecondsSinceEpoch;
    for (final utc in [true, false]) {
      expect(fromSerial(toSerial(at, utc: utc), utc: utc), at);
    }
    expect(toSerial(DateTime(2026).millisecondsSinceEpoch, utc: false), 46023);
  });
}
