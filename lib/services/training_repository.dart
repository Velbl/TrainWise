import 'dart:math';

import 'package:drift/drift.dart';

import '../data/database.dart';
import '../data/exercise_catalog.dart';
import '../data/routine_templates.dart';
import '../models/training.dart';
import '../utils/strength.dart';
import 'synced_store.dart';

extension ExerciseName on ExerciseRow {
  /// The name in [language], or the only one there is.
  String name(String language) =>
      (language == 'sr' ? nameSr ?? nameEn : nameEn ?? nameSr) ?? '?';
}

extension SetRowValues on SetRow {
  SetValues get values =>
      SetValues(kg: kg, reps: reps, seconds: seconds, warmup: warmup);
}

class RoutineItem {
  final RoutineExerciseRow row;
  final ExerciseRow exercise;
  const RoutineItem(this.row, this.exercise);
}

class RoutineView {
  final RoutineRow row;
  final List<RoutineItem> items;
  final DateTime? lastDone;
  const RoutineView(this.row, this.items, this.lastDone);
}

/// The sets of the previous workout with the same exercise.
class LastTime {
  /// Can differ from today's type when there is no earlier one of that type.
  final TrainingType type;
  final List<SetValues> sets;
  const LastTime(this.type, this.sets);
}

class WorkoutItem {
  final WorkoutExerciseRow row;
  final ExerciseRow exercise;
  final List<SetRow> sets;
  final LastTime? last;

  /// The routine's reps for this exercise, else the suggested ones.
  final RepRange reps;
  const WorkoutItem(this.row, this.exercise, this.sets, this.last, this.reps);

  int get doneSets => sets.where((s) => s.done).length;
  bool get hasOpenSets => sets.any((s) => !s.done);
}

class WorkoutView {
  final WorkoutRow row;
  final String? routineName;
  final List<WorkoutItem> items;
  const WorkoutView(this.row, this.routineName, this.items);

  int get doneSets => items.fold(0, (n, i) => n + i.doneSets);
  int get allSets => items.fold(0, (n, i) => n + i.sets.length);
}

class FinishSummary {
  final Duration duration;

  /// Working sets.
  final int sets;
  final double volume;
  final List<(ExerciseRow, PersonalRecord)> records;

  /// The workout differs from the routine it was started from.
  final bool routineChanged;
  const FinishSummary(
    this.duration,
    this.sets,
    this.volume,
    this.records, {
    required this.routineChanged,
  });
}

class HistoryEntry {
  final WorkoutRow row;
  final String? routineName;
  final List<(ExerciseRow, TrainingType)> exercises;
  final int sets;
  final double volume;
  const HistoryEntry(
    this.row,
    this.routineName,
    this.exercises,
    this.sets,
    this.volume,
  );
}

/// Exercises, routines and workouts. Every change is stored in one transaction
/// together with its entry in the outbox, so nothing can miss the backup.
class TrainingRepository {
  final SyncedStore _store;

  TrainingRepository(
    TwDatabase db, {
    DateTime Function()? clock,
    String Function()? newId,
  }) : _store = SyncedStore(db, clock: clock, newId: newId);

  TwDatabase get _db => _store.db;
  DateTime _clock() => _store.clock();
  String _newId() => _store.newId();

  /// Fires after any change to training, body data, goals or food.
  Stream<void> get changes => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.exercises,
      _db.routines,
      _db.routineExercises,
      _db.workouts,
      _db.workoutExercises,
      _db.sets,
      _db.bodyLog,
      _db.goals,
      _db.foods,
      _db.meals,
      _db.mealItems,
      _db.foodLog,
    ]),
  );

  // --- Writing ------------------------------------------------------------

  int _stamp([int old = 0]) => _store.stamp(old);

  Future<void> _put<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> row, {
    bool queue = true,
  }) => _store.put(table, id, row, queue: queue);

  Future<void> _putExercise(ExerciseRow r) =>
      _put(_db.exercises, r.id, r.copyWith(updatedAt: _stamp(r.updatedAt)));
  Future<void> _putRoutine(RoutineRow r) =>
      _put(_db.routines, r.id, r.copyWith(updatedAt: _stamp(r.updatedAt)));
  Future<void> _putRoutineExercise(RoutineExerciseRow r) => _put(
    _db.routineExercises,
    r.id,
    r.copyWith(updatedAt: _stamp(r.updatedAt)),
  );
  Future<void> _putWorkout(WorkoutRow r) =>
      _put(_db.workouts, r.id, r.copyWith(updatedAt: _stamp(r.updatedAt)));
  Future<void> _putWorkoutExercise(WorkoutExerciseRow r) => _put(
    _db.workoutExercises,
    r.id,
    r.copyWith(updatedAt: _stamp(r.updatedAt)),
  );

  /// A planned set isn't worth a row in the sheet until it is done. [was] is
  /// the stored version, if any.
  Future<void> _putSet(SetRow r, {SetRow? was}) => _put(
    _db.sets,
    r.id,
    r.copyWith(updatedAt: _stamp(r.updatedAt)),
    queue: r.done || (was?.done ?? false) || r.deletedAt != null,
  );

  Future<ExerciseRow> _exercise(String id) =>
      (_db.select(_db.exercises)..where((t) => t.id.equals(id))).getSingle();
  Future<RoutineRow> _routine(String id) =>
      (_db.select(_db.routines)..where((t) => t.id.equals(id))).getSingle();
  Future<WorkoutRow> _workout(String id) =>
      (_db.select(_db.workouts)..where((t) => t.id.equals(id))).getSingle();
  Future<WorkoutExerciseRow> _workoutExercise(String id) => (_db.select(
    _db.workoutExercises,
  )..where((t) => t.id.equals(id))).getSingle();
  Future<SetRow> _set(String id) =>
      (_db.select(_db.sets)..where((t) => t.id.equals(id))).getSingle();

  Future<List<WorkoutExerciseRow>> _exercisesOf(String workoutId) =>
      (_db.select(_db.workoutExercises)
            ..where((t) => t.workoutId.equals(workoutId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.position)]))
          .get();

  Future<List<SetRow>> _setsOf(Iterable<String> workoutExerciseIds) =>
      (_db.select(_db.sets)
            ..where(
              (t) =>
                  t.workoutExerciseId.isIn(workoutExerciseIds) &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.position)]))
          .get();

  Future<Map<String, ExerciseRow>> _exerciseMap() async => {
    for (final e in await _db.select(_db.exercises).get()) e.id: e,
  };

  // --- Exercises ----------------------------------------------------------

  Future<List<ExerciseRow>> exercises({bool archived = false}) => (_db.select(
    _db.exercises,
  )..where((t) => t.deletedAt.isNull() & t.archived.equals(archived))).get();

  /// Adds a catalog exercise, or returns the user's own copy of it.
  Future<ExerciseRow> addFromCatalog(CatalogExercise c) => _db.transaction(
    () async {
      final existing =
          await (_db.select(_db.exercises)
                ..where((t) => t.catalogId.equals(c.id) & t.deletedAt.isNull())
                ..limit(1))
              .getSingleOrNull();
      if (existing != null) {
        if (!existing.archived) return existing;
        final back = existing.copyWith(archived: false);
        await _putExercise(back);
        return back;
      }
      final row = ExerciseRow(
        id: _newId(),
        updatedAt: 0,
        catalogId: c.id,
        nameEn: c.en,
        nameSr: c.sr,
        muscleGroup: c.muscle,
        type: c.type,
        defaultTrainingType: TrainingType.hypertrophy,
        weightStep: c.step,
        note: '',
        archived: false,
      );
      await _putExercise(row);
      return row;
    },
  );

  /// A blank exercise for the edit page; stored by [saveExercise].
  ExerciseRow newExercise(String name, String language) => ExerciseRow(
    id: _newId(),
    updatedAt: 0,
    nameEn: language == 'sr' ? null : name,
    nameSr: language == 'sr' ? name : null,
    muscleGroup: MuscleGroup.chest,
    type: ExerciseType.weightReps,
    defaultTrainingType: TrainingType.hypertrophy,
    weightStep: 2.5,
    note: '',
    archived: false,
  );

  Future<void> saveExercise(ExerciseRow row) =>
      _db.transaction(() => _putExercise(row));

  // --- Routines -----------------------------------------------------------

  Future<List<RoutineView>> routines() async {
    final rows =
        await (_db.select(_db.routines)
              ..where((t) => t.deletedAt.isNull() & t.archived.equals(false))
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final items =
        await (_db.select(_db.routineExercises)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final exercises = await _exerciseMap();
    final lastStart = _db.workouts.startedAt.max();
    final last = {
      for (final r
          in await (_db.selectOnly(_db.workouts)
                ..addColumns([_db.workouts.routineId, lastStart])
                ..where(
                  _db.workouts.deletedAt.isNull() &
                      _db.workouts.finishedAt.isNotNull(),
                )
                ..groupBy([_db.workouts.routineId]))
              .get())
        r.read(_db.workouts.routineId): r.read(lastStart),
    };
    return [
      for (final r in rows)
        RoutineView(r, [
          for (final i in items)
            if (i.routineId == r.id)
              if (exercises[i.exerciseId] case final e?) RoutineItem(i, e),
        ], last[r.id]),
    ];
  }

  Future<String> createRoutine(String name) => _db.transaction(() async {
    final count = (await routines()).length;
    final row = RoutineRow(
      id: _newId(),
      updatedAt: 0,
      name: name,
      position: count,
      archived: false,
    );
    await _putRoutine(row);
    return row.id;
  });

  /// The user's own copy of a ready routine. Returns its id.
  Future<String> createFromTemplate(RoutineTemplate t, String language) =>
      _db.transaction(() async {
        final id = await createRoutine(t.name(language));
        for (final c in t.items) {
          await addRoutineExercise(id, await addFromCatalog(c));
        }
        return id;
      });

  Future<void> renameRoutine(String id, String name) => _db.transaction(
    () async => _putRoutine((await _routine(id)).copyWith(name: name)),
  );

  /// Hides the routine; workouts done with it keep its name.
  Future<void> archiveRoutine(String id, {bool archived = true}) =>
      _db.transaction(
        () async =>
            _putRoutine((await _routine(id)).copyWith(archived: archived)),
      );

  Future<List<RoutineExerciseRow>> _routineItems(String routineId) =>
      (_db.select(_db.routineExercises)
            ..where((t) => t.routineId.equals(routineId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.position)]))
          .get();

  Future<void> addRoutineExercise(String routineId, ExerciseRow exercise) =>
      _db.transaction(() async {
        final items = await _routineItems(routineId);
        await _putRoutineExercise(
          RoutineExerciseRow(
            id: _newId(),
            updatedAt: 0,
            routineId: routineId,
            exerciseId: exercise.id,
            position: items.isEmpty ? 0 : items.last.position + 1,
            trainingType: exercise.defaultTrainingType,
            targetSets: 3,
          ),
        );
      });

  Future<void> saveRoutineExercise(RoutineExerciseRow row) =>
      _db.transaction(() => _putRoutineExercise(row));

  Future<void> removeRoutineExercise(RoutineExerciseRow row) =>
      saveRoutineExercise(row.copyWith(deletedAt: Value(_stamp())));

  Future<void> undoRemoveRoutineExercise(RoutineExerciseRow row) =>
      _db.transaction(() async {
        final stored = await (_db.select(
          _db.routineExercises,
        )..where((t) => t.id.equals(row.id))).getSingle();
        await _putRoutineExercise(
          stored.copyWith(deletedAt: const Value(null)),
        );
      });

  Future<void> reorderRoutine(String routineId, List<String> ids) =>
      _db.transaction(() async {
        for (final r in await _routineItems(routineId)) {
          final position = ids.indexOf(r.id);
          if (position >= 0 && position != r.position) {
            await _putRoutineExercise(r.copyWith(position: position));
          }
        }
      });

  /// Whether any set was logged with it; its type must not change then.
  Future<bool> isExerciseUsed(String id) async =>
      (await (_db.select(_db.workoutExercises)
                ..where((t) => t.exerciseId.equals(id) & t.deletedAt.isNull())
                ..limit(1))
              .get())
          .isNotEmpty;

  // --- Suggested reps -----------------------------------------------------

  static String _repsKey(TrainingType t) => 'settings.reps.${t.name}';

  Future<Map<TrainingType, RepRange>> repRanges() async {
    final stored = {
      for (final m in await _db.select(_db.meta).get()) m.key: m.value,
    };
    return {
      for (final t in TrainingType.values)
        t: switch (stored[_repsKey(t)]?.split('-')) {
          [final min, final max] when int.tryParse(min) != null => RepRange(
            int.parse(min),
            int.tryParse(max),
          ),
          _ => RepRange.defaults[t]!,
        },
    };
  }

  Future<void> setRepRange(TrainingType type, RepRange range) => _db
      .into(_db.meta)
      .insertOnConflictUpdate(
        MetaCompanion.insert(
          key: _repsKey(type),
          value: '${range.min}-${range.max ?? ''}',
        ),
      );

  // --- Workout in progress ------------------------------------------------

  Future<WorkoutRow?> activeWorkout() =>
      (_db.select(_db.workouts)
            ..where((t) => t.finishedAt.isNull() & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.startedAt,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// Starts a workout from a routine, from a past workout, or empty. When one
  /// is already in progress, returns that one: it must not be lost.
  Future<String> startWorkout({String? routineId, String? copyOf}) =>
      _db.transaction(() async {
        if (await activeWorkout() case final active?) return active.id;
        final source = copyOf == null ? null : await _workout(copyOf);
        final workout = WorkoutRow(
          id: _newId(),
          updatedAt: 0,
          routineId: routineId ?? source?.routineId,
          startedAt: _clock(),
          note: '',
        );
        await _putWorkout(workout);
        if (source != null) {
          final items = await _exercisesOf(source.id);
          final sets = await _setsOf(items.map((i) => i.id));
          for (final (i, item) in items.indexed) {
            final added = await _insertExercise(
              workout.id,
              item.exerciseId,
              item.trainingType,
              i,
            );
            await _insertSets(added, [
              for (final s in sets)
                if (s.workoutExerciseId == item.id && s.done) s.values,
            ]);
          }
        } else if (routineId != null) {
          for (final (i, item) in (await _routineItems(routineId)).indexed) {
            final added = await _insertExercise(
              workout.id,
              item.exerciseId,
              item.trainingType,
              i,
            );
            await _planSets(
              added,
              targetSets: item.targetSets,
              reps: item.repsMin,
            );
          }
        }
        return workout.id;
      });

  Future<WorkoutExerciseRow> _insertExercise(
    String workoutId,
    String exerciseId,
    TrainingType type,
    int position,
  ) async {
    final row = WorkoutExerciseRow(
      id: _newId(),
      updatedAt: 0,
      workoutId: workoutId,
      exerciseId: exerciseId,
      position: position,
      trainingType: type,
      note: '',
    );
    await _putWorkoutExercise(row);
    return row;
  }

  Future<void> _insertSets(
    WorkoutExerciseRow item,
    List<SetValues> sets, {
    int from = 0,
  }) async {
    for (final (i, s) in sets.indexed) {
      await _putSet(
        SetRow(
          id: _newId(),
          updatedAt: 0,
          workoutExerciseId: item.id,
          position: from + i,
          kg: s.kg,
          reps: s.reps,
          seconds: s.seconds,
          warmup: s.warmup,
          done: false,
        ),
      );
    }
  }

  /// Fills in last time's sets. The number of working sets follows the plan,
  /// extra ones repeat the last. [keep] sets are already there.
  Future<void> _planSets(
    WorkoutExerciseRow item, {
    int? targetSets,
    int? reps,
    List<SetRow> keep = const [],
  }) async {
    final workout = await _workout(item.workoutId);
    final exercise = await _exercise(item.exerciseId);
    final last = await _lastTime(item, workout);
    final warmups = last?.sets.where((s) => s.warmup).toList() ?? const [];
    final working = last?.sets.where((s) => !s.warmup).toList() ?? const [];
    final range = (await repRanges())[item.trainingType]!;
    final count = targetSets ?? (working.isEmpty ? 3 : working.length);
    final isTime = exercise.type == ExerciseType.time;
    final blank = SetValues(
      kg: exercise.type == ExerciseType.bodyweight ? 0 : null,
      reps: isTime ? null : reps ?? range.min,
      seconds: isTime ? 30 : null,
    );
    final plan = [
      ...warmups,
      for (var i = 0; i < count; i++)
        working.isEmpty ? blank : working[min(i, working.length - 1)],
    ];
    await _insertSets(
      item,
      plan.skip(keep.length).toList(),
      from: keep.isEmpty ? 0 : keep.last.position + 1,
    );
  }

  /// The latest earlier workout with this exercise: the same training type if
  /// there is one, else any.
  Future<LastTime?> _lastTime(
    WorkoutExerciseRow item,
    WorkoutRow workout,
  ) async {
    final we = _db.workoutExercises, w = _db.workouts, s = _db.sets;
    Future<LastTime?> find(TrainingType? type) async {
      final query =
          _db.select(we).join([
              innerJoin(w, w.id.equalsExp(we.workoutId)),
              innerJoin(s, s.workoutExerciseId.equalsExp(we.id)),
            ])
            ..where(
              we.exerciseId.equals(item.exerciseId) &
                  we.deletedAt.isNull() &
                  w.deletedAt.isNull() &
                  w.finishedAt.isNotNull() &
                  w.id.equals(workout.id).not() &
                  w.startedAt.isSmallerOrEqualValue(workout.startedAt) &
                  s.done.equals(true) &
                  s.warmup.equals(false) &
                  s.deletedAt.isNull(),
            )
            ..orderBy([
              OrderingTerm.desc(w.startedAt),
              OrderingTerm.desc(we.position),
            ])
            ..limit(1);
      if (type != null) query.where(we.trainingType.equalsValue(type));
      final found = (await query.getSingleOrNull())?.readTable(we);
      if (found == null) return null;
      final sets = await _setsOf([found.id]);
      return LastTime(found.trainingType, [
        for (final x in sets)
          if (x.done) x.values,
      ]);
    }

    return await find(item.trainingType) ?? await find(null);
  }

  Future<WorkoutView?> workout(String id) async {
    final row = await (_db.select(
      _db.workouts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    if (row == null) return null;
    final items = await _exercisesOf(id);
    final sets = await _setsOf(items.map((i) => i.id));
    final exercises = await _exerciseMap();
    final ranges = await repRanges();
    final plan = row.routineId == null
        ? const <RoutineExerciseRow>[]
        : await _routineItems(row.routineId!);
    final views = <WorkoutItem>[];
    for (final i in items) {
      final exercise = exercises[i.exerciseId];
      if (exercise == null) continue;
      final planned = plan
          .where(
            (p) =>
                p.exerciseId == i.exerciseId &&
                p.trainingType == i.trainingType &&
                p.repsMin != null,
          )
          .firstOrNull;
      views.add(
        WorkoutItem(
          i,
          exercise,
          [
            for (final s in sets)
              if (s.workoutExerciseId == i.id) s,
          ],
          await _lastTime(i, row),
          planned == null
              ? ranges[i.trainingType]!
              : RepRange(planned.repsMin!, planned.repsMax),
        ),
      );
    }
    return WorkoutView(row, await _routineName(row.routineId), views);
  }

  Future<String?> _routineName(String? id) async => id == null
      ? null
      : (await (_db.select(
          _db.routines,
        )..where((t) => t.id.equals(id))).getSingleOrNull())?.name;

  /// Stores a set's numbers. A changed weight carries over to the following
  /// open sets that had the same one.
  Future<void> updateSet(String id, SetValues v, {bool? done}) =>
      _db.transaction(() async {
        final old = await _set(id);
        await _putSet(
          old.copyWith(
            kg: Value(v.kg),
            reps: Value(v.reps),
            seconds: Value(v.seconds),
            done: done ?? old.done,
          ),
          was: old,
        );
        if (old.done || v.kg == old.kg) return;
        for (final s in await _setsOf([old.workoutExerciseId])) {
          if (s.position > old.position &&
              !s.done &&
              s.kg == old.kg &&
              s.warmup == old.warmup) {
            await _putSet(s.copyWith(kg: Value(v.kg)), was: s);
          }
        }
      });

  Future<void> setDone(String id, {required bool done}) =>
      _db.transaction(() async {
        final old = await _set(id);
        await _putSet(old.copyWith(done: done), was: old);
      });

  Future<void> toggleWarmup(String id) => _db.transaction(() async {
    final old = await _set(id);
    await _putSet(old.copyWith(warmup: !old.warmup), was: old);
  });

  /// Adds an open set like the last one.
  Future<void> addSet(String workoutExerciseId) => _db.transaction(() async {
    final item = await _workoutExercise(workoutExerciseId);
    final sets = await _setsOf([workoutExerciseId]);
    if (sets.isEmpty) return _planSets(item, targetSets: 1);
    final last = sets.last;
    await _insertSets(item, [
      SetValues(kg: last.kg, reps: last.reps, seconds: last.seconds),
    ], from: last.position + 1);
  });

  Future<void> deleteSet(String id) => _db.transaction(() async {
    final old = await _set(id);
    await _putSet(old.copyWith(deletedAt: Value(_stamp())), was: old);
  });

  Future<void> undoDeleteSet(String id) => _db.transaction(() async {
    final old = await _set(id);
    await _putSet(old.copyWith(deletedAt: const Value(null)), was: old);
  });

  Future<String> addExercise(String workoutId, ExerciseRow exercise) =>
      _db.transaction(() async {
        final items = await _exercisesOf(workoutId);
        final item = await _insertExercise(
          workoutId,
          exercise.id,
          exercise.defaultTrainingType,
          items.isEmpty ? 0 : items.last.position + 1,
        );
        await _planSets(item);
        return item.id;
      });

  /// Changes today's type. Done sets stay; open ones follow the last time
  /// with the new type.
  Future<void> setTrainingType(String workoutExerciseId, TrainingType type) =>
      _db.transaction(() async {
        final item = (await _workoutExercise(workoutExerciseId))
            .copyWith(trainingType: type);
        await _putWorkoutExercise(item);
        final sets = await _setsOf([workoutExerciseId]);
        final done = sets.where((s) => s.done).toList();
        if (done.length == sets.length) return;
        await _removeOpen(sets);
        await _planSets(
          item,
          targetSets: sets.where((s) => !s.warmup).length,
          keep: done,
        );
      });

  Future<void> _removeOpen(Iterable<SetRow> sets) async {
    for (final s in sets.where((s) => !s.done)) {
      await _putSet(s.copyWith(deletedAt: Value(_stamp())), was: s);
    }
  }

  /// Replaces an exercise for today. Sets already done stay with the old one,
  /// and the new one comes right after it. Returns the new item's id.
  Future<String> swapExercise(String workoutExerciseId, ExerciseRow exercise) =>
      _db.transaction(() async {
        final old = await _workoutExercise(workoutExerciseId);
        final items = await _exercisesOf(old.workoutId);
        final sets = await _setsOf([old.id]);
        final hasDone = sets.any((s) => s.done);
        await _removeOpen(sets);
        if (!hasDone) {
          await _putWorkoutExercise(old.copyWith(deletedAt: Value(_stamp())));
        } else {
          for (final i in items.where((i) => i.position > old.position)) {
            await _putWorkoutExercise(i.copyWith(position: i.position + 1));
          }
        }
        final item = await _insertExercise(
          old.workoutId,
          exercise.id,
          exercise.defaultTrainingType,
          old.position + (hasDone ? 1 : 0),
        );
        await _planSets(
          item,
          targetSets: max(1, sets.where((s) => !s.done && !s.warmup).length),
        );
        return item.id;
      });

  Future<void> removeExercise(String workoutExerciseId) =>
      _db.transaction(() async {
        final stamp = _stamp();
        for (final s in await _setsOf([workoutExerciseId])) {
          await _putSet(s.copyWith(deletedAt: Value(stamp)), was: s);
        }
        final item = await _workoutExercise(workoutExerciseId);
        await _putWorkoutExercise(item.copyWith(deletedAt: Value(stamp)));
      });

  Future<void> undoRemoveExercise(String workoutExerciseId) =>
      _db.transaction(() async {
        final item = await _workoutExercise(workoutExerciseId);
        final stamp = item.deletedAt;
        if (stamp == null) return;
        await _putWorkoutExercise(item.copyWith(deletedAt: const Value(null)));
        await _undeleteSets(workoutExerciseId, stamp);
      });

  Future<void> _undeleteSets(String workoutExerciseId, int stamp) async {
    final sets =
        await (_db.select(_db.sets)..where(
              (t) =>
                  t.workoutExerciseId.equals(workoutExerciseId) &
                  t.deletedAt.equals(stamp),
            ))
            .get();
    for (final s in sets) {
      await _putSet(s.copyWith(deletedAt: const Value(null)), was: s);
    }
  }

  Future<void> reorderExercises(String workoutId, List<String> ids) =>
      _db.transaction(() async {
        for (final r in await _exercisesOf(workoutId)) {
          final position = ids.indexOf(r.id);
          if (position >= 0 && position != r.position) {
            await _putWorkoutExercise(r.copyWith(position: position));
          }
        }
      });

  Future<void> setExerciseNote(String id, {int? feeling, String note = ''}) =>
      _db.transaction(() async {
        final old = await _workoutExercise(id);
        await _putWorkoutExercise(
          old.copyWith(feeling: Value(feeling), note: note),
        );
      });

  Future<void> setWorkoutNote(String id, {int? feeling, String note = ''}) =>
      _db.transaction(() async {
        final old = await _workout(id);
        await _putWorkout(old.copyWith(feeling: Value(feeling), note: note));
      });

  // --- Finishing ----------------------------------------------------------

  /// Now, or the last logged set when the user forgot to finish.
  DateTime _finishTime(WorkoutView view) {
    final now = _clock();
    final stamps = [
      for (final i in view.items)
        for (final s in i.sets)
          if (s.done) s.updatedAt,
    ];
    if (stamps.isEmpty) return now;
    final last = DateTime.fromMillisecondsSinceEpoch(stamps.reduce(max));
    return now.difference(last) > const Duration(hours: 1) ? last : now;
  }

  Future<FinishSummary> finishSummary(String id) async {
    final view = (await workout(id))!;
    final records = <(ExerciseRow, PersonalRecord)>[];
    final seen = <String>{};
    for (final item in view.items) {
      if (!seen.add(item.exercise.id)) continue;
      final today = [
        for (final i in view.items)
          if (i.exercise.id == item.exercise.id)
            for (final s in i.sets)
              if (s.done && _countsForRecord(item.exercise, i.row, s)) s.values,
      ];
      final record = findRecord(
        item.exercise.type,
        today,
        await _earlierSets(item.exercise, view.row),
      );
      if (record != null) records.add((item.exercise, record));
    }
    final done = [
      for (final i in view.items)
        for (final s in i.sets)
          if (s.done && !s.warmup) s.values,
    ];
    return FinishSummary(
      (view.row.finishedAt ?? _finishTime(view)).difference(view.row.startedAt),
      done.length,
      volume(done),
      records,
      routineChanged: await _routineChanged(view),
    );
  }

  static bool _countsForRecord(
    ExerciseRow e,
    WorkoutExerciseRow item,
    SetRow s,
  ) => e.type == ExerciseType.weightReps
      ? countsForStrength(item.trainingType, warmup: s.warmup)
      : !s.warmup;

  Future<List<SetValues>> _earlierSets(
    ExerciseRow exercise,
    WorkoutRow before,
  ) async {
    final we = _db.workoutExercises, w = _db.workouts, s = _db.sets;
    final rows =
        await (_db.select(s).join([
              innerJoin(we, we.id.equalsExp(s.workoutExerciseId)),
              innerJoin(w, w.id.equalsExp(we.workoutId)),
            ])..where(
              we.exerciseId.equals(exercise.id) &
                  we.deletedAt.isNull() &
                  w.deletedAt.isNull() &
                  w.finishedAt.isNotNull() &
                  w.id.equals(before.id).not() &
                  w.startedAt.isSmallerOrEqualValue(before.startedAt) &
                  s.done.equals(true) &
                  s.deletedAt.isNull(),
            ))
            .get();
    return [
      for (final r in rows)
        if (_countsForRecord(exercise, r.readTable(we), r.readTable(s)))
          r.readTable(s).values,
    ];
  }

  /// What the routine would look like after this workout. Open sets count too:
  /// stopping early must not remove anything from the routine.
  static List<(String, TrainingType, int)> _asPlan(WorkoutView view) => [
    for (final i in view.items)
      if (i.sets.where((s) => !s.warmup).length case final sets when sets > 0)
        (i.exercise.id, i.row.trainingType, sets),
  ];

  Future<bool> _routineChanged(WorkoutView view) async {
    final id = view.row.routineId;
    if (id == null || (await _routine(id)).archived) return false;
    final plan = [
      for (final r in await _routineItems(id))
        (r.exerciseId, r.trainingType, r.targetSets),
    ];
    final today = _asPlan(view);
    if (today.isEmpty || plan.length != today.length) return today.isNotEmpty;
    return Iterable.generate(plan.length).any((i) => plan[i] != today[i]);
  }

  /// Finishes the workout: open sets and exercises without a done set go.
  /// With [updateRoutine] the routine takes over today's exercises, order,
  /// types and number of sets.
  Future<void> finishWorkout(
    String id, {
    bool updateRoutine = false,
  }) => _db.transaction(() async {
    final view = (await workout(id))!;
    await _removeUnused(view);
    await _putWorkout(view.row.copyWith(finishedAt: Value(_finishTime(view))));
    final routineId = view.row.routineId;
    if (!updateRoutine || routineId == null) return;
    final old = await _routineItems(routineId);
    final unused = [...old];
    for (final (position, (exerciseId, type, sets)) in _asPlan(view).indexed) {
      // Keep the same record, and its rep range, for the same exercise.
      final same = unused.where((r) => r.exerciseId == exerciseId).firstOrNull;
      unused.remove(same);
      final sameType = same?.trainingType == type;
      await _putRoutineExercise(
        RoutineExerciseRow(
          id: same?.id ?? _newId(),
          updatedAt: same?.updatedAt ?? 0,
          routineId: routineId,
          exerciseId: exerciseId,
          position: position,
          trainingType: type,
          targetSets: sets,
          repsMin: sameType ? same!.repsMin : null,
          repsMax: sameType ? same!.repsMax : null,
        ),
      );
    }
    for (final r in unused) {
      await _putRoutineExercise(r.copyWith(deletedAt: Value(_stamp())));
    }
  });

  Future<void> _removeUnused(WorkoutView view) async {
    for (final i in view.items) {
      await _removeOpen(i.sets);
      if (i.doneSets == 0) {
        await _putWorkoutExercise(i.row.copyWith(deletedAt: Value(_stamp())));
      }
    }
  }

  /// After editing a past workout: drops sets that were added but not done.
  Future<void> tidyWorkout(String id) => _db.transaction(() async {
    final view = await workout(id);
    if (view != null && view.row.finishedAt != null) await _removeUnused(view);
  });

  /// Deletes a workout, also the one in progress.
  Future<void> deleteWorkout(String id) => _db.transaction(() async {
    final stamp = _stamp();
    for (final i in await _exercisesOf(id)) {
      for (final s in await _setsOf([i.id])) {
        await _putSet(s.copyWith(deletedAt: Value(stamp)), was: s);
      }
      await _putWorkoutExercise(i.copyWith(deletedAt: Value(stamp)));
    }
    await _putWorkout((await _workout(id)).copyWith(deletedAt: Value(stamp)));
  });

  /// Brings back exactly what [deleteWorkout] deleted.
  Future<void> undoDeleteWorkout(String id) => _db.transaction(() async {
    final row = await _workout(id);
    final stamp = row.deletedAt;
    if (stamp == null) return;
    await _putWorkout(row.copyWith(deletedAt: const Value(null)));
    final items = await (_db.select(
      _db.workoutExercises,
    )..where((t) => t.workoutId.equals(id) & t.deletedAt.equals(stamp))).get();
    for (final i in items) {
      await _putWorkoutExercise(i.copyWith(deletedAt: const Value(null)));
      await _undeleteSets(i.id, stamp);
    }
  });

  // --- History ------------------------------------------------------------

  /// Finished workouts, newest first.
  Future<List<HistoryEntry>> history() async {
    final workouts =
        await (_db.select(_db.workouts)
              ..where((t) => t.finishedAt.isNotNull() & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
            .get();
    final exercises = await _exerciseMap();
    final routineNames = {
      for (final r in await _db.select(_db.routines).get()) r.id: r.name,
    };
    final items = <String, List<WorkoutExerciseRow>>{};
    for (final i
        in await (_db.select(_db.workoutExercises)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get()) {
      (items[i.workoutId] ??= []).add(i);
    }
    final sets = <String, List<SetValues>>{};
    for (final s
        in await (_db.select(_db.sets)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.done.equals(true) &
                  t.warmup.equals(false),
            ))
            .get()) {
      (sets[s.workoutExerciseId] ??= []).add(s.values);
    }
    return [
      for (final w in workouts)
        () {
          final own = items[w.id] ?? const <WorkoutExerciseRow>[];
          final ownSets = [for (final i in own) ...?sets[i.id]];
          return HistoryEntry(
            w,
            routineNames[w.routineId],
            [
              for (final i in own)
                if (exercises[i.exerciseId] case final e?) (e, i.trainingType),
            ],
            ownSets.length,
            volume(ownSets),
          );
        }(),
    ];
  }
}
