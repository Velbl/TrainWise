import 'package:drift/drift.dart';

import '../data/database.dart';
import '../models/food.dart';
import '../models/progress.dart';
import '../models/training.dart';
import '../utils/progress.dart';
import 'food_repository.dart';
import 'synced_store.dart';
import 'training_repository.dart';

class GoalView {
  final GoalRow row;

  /// For strength goals.
  final ExerciseRow? exercise;
  final GoalProgress progress;

  /// Weeks in a row, for consistency goals.
  final int streak;

  /// For daily food targets: the average of the [loggedDays] among the last
  /// 7 days, without today.
  final double? average;
  final int loggedDays;
  const GoalView(
    this.row,
    this.exercise,
    this.progress, {
    this.streak = 0,
    this.average,
    this.loggedDays = 0,
  });
}

/// Everything the charts are calculated from.
class ProgressData {
  final List<SetFact> sets;
  final List<Point> weights;
  final Map<String, ExerciseRow> exercises;

  /// Start days of finished workouts.
  final List<DateTime> workouts;
  const ProgressData(this.sets, this.weights, this.exercises, this.workouts);
}

class HomeData {
  final List<GoalView> goals;
  final ProgressData data;
  final RoutineView? next;
  final bool isTraining;

  /// Workouts a week from the consistency goal, if there is one.
  final int? perWeek;

  /// Eaten today, and the daily targets.
  final Nutrition food;
  final FoodTargets targets;
  const HomeData(
    this.goals,
    this.data,
    this.next, {
    required this.isTraining,
    required this.perWeek,
    required this.food,
    required this.targets,
  });
}

/// Body measurements, goals and the numbers behind the charts.
class ProgressRepository {
  final SyncedStore _store;
  final TrainingRepository _training;
  ProgressRepository(
    TwDatabase db,
    this._training, {
    DateTime Function()? clock,
  }) : _store = SyncedStore(db, clock: clock),
       _food = FoodRepository(db, clock: clock);

  final FoodRepository _food;

  TwDatabase get _db => _store.db;
  DateTime get today => _store.clock();

  // --- Body ---------------------------------------------------------------

  /// Newest first.
  Future<List<BodyRow>> bodyLog([BodyMetric? metric]) {
    final query = _db.select(_db.bodyLog)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    if (metric != null) query.where((t) => t.metric.equalsValue(metric));
    return query.get();
  }

  static List<Point> points(List<BodyRow> newestFirst) => [
    for (final r in newestFirst.reversed)
      (day: dayFromKey(r.date), value: r.value),
  ];

  /// Stores values of one day. A second value on the same day replaces the
  /// first, so the averages never count a day twice.
  Future<void> saveBody(DateTime day, Map<BodyMetric, double> values) =>
      _db.transaction(() async {
        for (final MapEntry(key: metric, value: value) in values.entries) {
          final old =
              await (_db.select(_db.bodyLog)
                    ..where(
                      (t) =>
                          t.date.equals(dayKey(day)) &
                          t.metric.equalsValue(metric) &
                          t.deletedAt.isNull(),
                    )
                    ..limit(1))
                  .getSingleOrNull();
          final row = BodyRow(
            id: old?.id ?? _store.newId(),
            updatedAt: _store.stamp(old?.updatedAt ?? 0),
            date: dayKey(day),
            metric: metric,
            value: value,
          );
          await _store.put(_db.bodyLog, row.id, row);
        }
      });

  Future<void> setBodyDeleted(String id, {required bool deleted}) =>
      _db.transaction(() async {
        final old = await (_db.select(
          _db.bodyLog,
        )..where((t) => t.id.equals(id))).getSingle();
        final stamp = _store.stamp(old.updatedAt);
        await _store.put(
          _db.bodyLog,
          id,
          old.copyWith(
            updatedAt: stamp,
            deletedAt: Value(deleted ? stamp : null),
          ),
        );
      });

  /// The 7-day average, or null when no weight was logged.
  Future<double?> weightNow() async =>
      sevenDayAverage(points(await bodyLog(BodyMetric.weight)))
          .lastOrNull
          ?.value;

  /// The target of the weight goal, if there is one.
  Future<double?> weightTarget() async =>
      (await (_db.select(_db.goals)
                ..where(
                  (t) =>
                      t.deletedAt.isNull() &
                      t.type.equalsValue(GoalType.bodyWeight) &
                      t.status.equalsValue(GoalStatus.active),
                )
                ..limit(1))
              .getSingleOrNull())
          ?.target;

  static const _extrasKey = 'settings.bodyExtras';

  /// Whether measurements other than weight are shown; off by default.
  Future<bool> showsExtras() async =>
      (await (_db.select(
        _db.meta,
      )..where((m) => m.key.equals(_extrasKey))).getSingleOrNull())?.value ==
      '1';

  Future<void> setShowsExtras(bool on) => _db
      .into(_db.meta)
      .insertOnConflictUpdate(
        MetaCompanion.insert(key: _extrasKey, value: on ? '1' : '0'),
      );

  // --- Charts -------------------------------------------------------------

  Future<ProgressData> data() async {
    final we = _db.workoutExercises, w = _db.workouts, s = _db.sets;
    final exercises = {
      for (final e in await _db.select(_db.exercises).get()) e.id: e,
    };
    // Only the needed columns: this reads every set ever done.
    final query =
        _db.selectOnly(s).join([
            innerJoin(we, we.id.equalsExp(s.workoutExerciseId)),
            innerJoin(w, w.id.equalsExp(we.workoutId)),
          ])
          ..addColumns([
            we.workoutId,
            we.exerciseId,
            we.trainingType,
            w.startedAt,
            s.kg,
            s.reps,
            s.seconds,
          ])
          ..where(
            s.done.equals(true) &
                s.warmup.equals(false) &
                s.deletedAt.isNull() &
                we.deletedAt.isNull() &
                w.deletedAt.isNull() &
                w.finishedAt.isNotNull(),
          )
          ..orderBy([OrderingTerm(expression: w.startedAt)]);
    final days = <String, DateTime>{};
    final sets = <SetFact>[];
    for (final r in await query.get()) {
      final exercise = exercises[r.read(we.exerciseId)];
      if (exercise == null) continue;
      final workoutId = r.read(we.workoutId)!;
      sets.add(
        SetFact(
          workoutId: workoutId,
          exerciseId: exercise.id,
          day: days[workoutId] ??= () {
            final at = r.read(w.startedAt)!;
            return DateTime(at.year, at.month, at.day);
          }(),
          exerciseType: exercise.type,
          muscle: exercise.muscleGroup,
          training: r.readWithConverter(we.trainingType)!,
          kg: r.read(s.kg),
          reps: r.read(s.reps),
          seconds: r.read(s.seconds),
        ),
      );
    }
    final workouts = await (_db.select(
      w,
    )..where((t) => t.finishedAt.isNotNull() & t.deletedAt.isNull())).get();
    return ProgressData(
      sets,
      points(await bodyLog(BodyMetric.weight)),
      exercises,
      [for (final x in workouts) x.startedAt],
    );
  }

  // --- Goals --------------------------------------------------------------

  Future<List<GoalView>> goals([ProgressData? known]) async {
    final rows =
        await (_db.select(_db.goals)
              ..where(
                (t) =>
                    t.deletedAt.isNull() &
                    t.status.equalsValue(GoalStatus.active),
              )
              ..orderBy([
                (t) => OrderingTerm(expression: t.startDate),
                (t) => OrderingTerm(expression: t.id),
              ]))
            .get();
    if (rows.isEmpty) return const [];
    final data = known ?? await this.data();
    final days = rows.any((g) => g.type.isFood)
        ? await _food.days()
        : const <DayTotal>[];
    return [for (final g in rows) _view(g, data, days)];
  }

  GoalView _foodView(GoalRow g, List<DayTotal> days) {
    final isKcal = g.type == GoalType.kcal;
    double? value(DayTotal d) => isKcal ? d.total.kcal : d.total.protein;
    double? now;
    final recent = <double>[];
    for (final d in days) {
      final age = daysBetween(d.day, today);
      if (age == 0) now = value(d);
      if (age >= 1 && age <= 7) recent.addAll([?value(d)]);
    }
    final reached =
        now != null && (isKcal ? isNearKcal(now, g.target) : now >= g.target);
    return GoalView(
      g,
      null,
      GoalProgress(
        isKcal ? GoalMeasure.kcal : GoalMeasure.protein,
        now,
        g.target,
        reached ? 1 : ((now ?? 0) / g.target).clamp(0, 0.999).toDouble(),
      ),
      average: recent.isEmpty
          ? null
          : recent.reduce((a, b) => a + b) / recent.length,
      loggedDays: recent.length,
    );
  }

  GoalView _view(GoalRow g, ProgressData data, List<DayTotal> days) {
    switch (g.type) {
      case GoalType.strength:
        final exercise = data.exercises[g.exerciseId];
        return GoalView(
          g,
          exercise,
          strengthGoal(
            sets: [
              for (final s in data.sets)
                if (s.exerciseId == g.exerciseId) s,
            ],
            exerciseType: exercise?.type ?? ExerciseType.weightReps,
            kg: g.target,
            reps: g.targetReps ?? 1,
            training: g.trainingType,
            today: today,
          ),
        );
      case GoalType.bodyWeight:
        return GoalView(
          g,
          null,
          weightGoal(
            weights: data.weights,
            start: g.startValue ?? g.target,
            target: g.target,
            today: today,
          ),
        );
      case GoalType.consistency:
        final count = workoutsThisWeek(data.workouts, today);
        final target = g.target.round();
        return GoalView(
          g,
          null,
          GoalProgress(
            GoalMeasure.workouts,
            count.toDouble(),
            g.target,
            (count / target).clamp(0, 1).toDouble(),
          ),
          streak: weekStreak(data.workouts, target, today),
        );
      case GoalType.protein || GoalType.kcal:
        return _foodView(g, days);
    }
  }

  /// A blank goal for the edit page; stored by [saveGoal].
  GoalRow newGoal(GoalType type) => GoalRow(
    id: _store.newId(),
    updatedAt: 0,
    type: type,
    target: 0,
    direction: type == GoalType.kcal ? GoalDirection.near : GoalDirection.up,
    startDate: dayKey(today),
    status: GoalStatus.active,
  );

  Future<void> saveGoal(GoalRow row) => _db.transaction(
    () => _store.put(
      _db.goals,
      row.id,
      row.copyWith(updatedAt: _store.stamp(row.updatedAt)),
    ),
  );

  Future<void> setGoalDeleted(String id, {required bool deleted}) =>
      _db.transaction(() async {
        final old = await (_db.select(
          _db.goals,
        )..where((t) => t.id.equals(id))).getSingle();
        final stamp = _store.stamp(old.updatedAt);
        await _store.put(
          _db.goals,
          id,
          old.copyWith(
            updatedAt: stamp,
            deletedAt: Value(deleted ? stamp : null),
          ),
        );
      });

  // --- Home ---------------------------------------------------------------

  Future<HomeData> home() async {
    final data = await this.data();
    final goals = await this.goals(data);
    final routines = [
      for (final r in await _training.routines())
        if (r.items.isNotEmpty) r,
    ];
    return HomeData(
      goals,
      data,
      nextRoutine(routines),
      isTraining: await _training.activeWorkout() != null,
      perWeek: goals
          .where((g) => g.row.type == GoalType.consistency)
          .firstOrNull
          ?.row
          .target
          .round(),
      food: await _food.total(today),
      targets: await _food.targets(),
    );
  }

  /// The one after the routine done last, in the user's order.
  static RoutineView? nextRoutine(List<RoutineView> routines) {
    if (routines.isEmpty) return null;
    var last = -1;
    for (final (i, r) in routines.indexed) {
      if (r.lastDone != null &&
          (last < 0 || r.lastDone!.isAfter(routines[last].lastDone!))) {
        last = i;
      }
    }
    return routines[(last + 1) % routines.length];
  }
}
