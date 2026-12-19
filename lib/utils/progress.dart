import 'dart:math';

import '../models/progress.dart';
import '../models/training.dart';
import 'strength.dart';

/// A value on a calendar day.
typedef Point = ({DateTime day, double value});

/// One done working set with everything the charts need.
class SetFact {
  final String workoutId, exerciseId;
  final DateTime day;
  final ExerciseType exerciseType;
  final MuscleGroup muscle;
  final TrainingType training;
  final double? kg;
  final int? reps;
  final int? seconds;
  const SetFact({
    required this.workoutId,
    required this.exerciseId,
    required this.day,
    required this.exerciseType,
    required this.muscle,
    required this.training,
    this.kg,
    this.reps,
    this.seconds,
  });
}

/// The weekly numbers that can be shown as a trend.
enum WeeklyMetric { workouts, sets, reps, volume, averageKg }

/// The body weight closest in time to [day], or null when none was logged.
/// [weights] are in order of date.
double? weightNear(List<Point> weights, DateTime day) {
  if (weights.isEmpty) return null;
  // The first weight that isn't before the day.
  var low = 0, high = weights.length;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (weights[middle].day.isBefore(day)) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  if (low == 0) return weights.first.value;
  final before = weights[low - 1];
  if (low == weights.length) return before.value;
  final after = weights[low];
  return daysBetween(before.day, day) <= daysBetween(day, after.day)
      ? before.value
      : after.value;
}

/// Estimated 1RM of a set, or null when it says nothing about strength. For
/// bodyweight exercises the body itself is part of the load.
double? estimatedStrength(SetFact s, double? bodyWeight) {
  if (!countsForStrength(s.training, warmup: false)) return null;
  return switch (s.exerciseType) {
    ExerciseType.time => null,
    ExerciseType.weightReps => estimatedOneRepMax(s.kg, s.reps),
    ExerciseType.bodyweight =>
      bodyWeight == null
          ? null
          : estimatedOneRepMax(bodyWeight + (s.kg ?? 0), s.reps),
  };
}

/// Best estimated 1RM for each exercise and week (by its Monday).
Map<String, Map<DateTime, double>> weeklyBest(
  Iterable<SetFact> sets,
  List<Point> weights,
) {
  final near = <DateTime, double?>{};
  final mondays = <DateTime, DateTime>{};
  final result = <String, Map<DateTime, double>>{};
  for (final s in sets) {
    final value = estimatedStrength(
      s,
      s.exerciseType == ExerciseType.bodyweight
          ? near.putIfAbsent(s.day, () => weightNear(weights, s.day))
          : null,
    );
    if (value == null) continue;
    final weeks = result[s.exerciseId] ??= {};
    final week = mondays[s.day] ??= weekOf(s.day);
    weeks[week] = max(weeks[week] ?? 0, value);
  }
  return result;
}

DateTime _nextWeek(DateTime w) => DateTime(w.year, w.month, w.day + 7);

/// Whether the user is getting stronger across all exercises. Starts at 100;
/// each week it moves by the geometric mean of the changes of the exercises
/// with a value in both weeks. So a lift that goes up and back down leaves no
/// gain, a new exercise causes no jump, and heavy lifts don't dominate.
///
/// A skipped exercise keeps its value for up to [carryWeeks] weeks.
List<Point> strengthTrend(
  Map<String, Map<DateTime, double>> best, {
  int carryWeeks = 4,
}) {
  final trained = {for (final weeks in best.values) ...weeks.keys}.toList()
    ..sort();
  if (trained.isEmpty) return const [];
  final result = <Point>[(day: trained.first, value: 100)];
  var index = 100.0;
  // Exercise -> its value and how many weeks old that is.
  var held = {
    for (final e in best.entries)
      if (e.value[trained.first] case final v?) e.key: (v, 0),
  };
  for (
    var week = _nextWeek(trained.first);
    !week.isAfter(trained.last);
    week = _nextWeek(week)
  ) {
    final now = <String, (double, int)>{};
    var sum = 0.0, count = 0;
    for (final e in best.entries) {
      final before = held[e.key];
      final today = e.value[week];
      if (today != null) {
        now[e.key] = (today, 0);
      } else if (before != null && before.$2 < carryWeeks) {
        now[e.key] = (before.$1, before.$2 + 1);
      }
      if (before != null && now[e.key] != null) {
        sum += log(now[e.key]!.$1 / before.$1);
        count++;
      }
    }
    if (count > 0) index *= exp(sum / count);
    result.add((day: week, value: index));
    held = now;
  }
  return result;
}

/// Points from [start] on, as percent change since the first of them.
List<Point> changeSince(List<Point> points, DateTime? start) {
  final shown = [
    for (final p in points)
      if (start == null || !p.day.isBefore(start)) p,
  ];
  if (shown.isEmpty) return const [];
  final base = shown.first.value;
  return [
    for (final p in shown) (day: p.day, value: (p.value / base - 1) * 100),
  ];
}

/// For each logged day the average of the logged values of the last 7 days.
/// [points] are in order of date.
List<Point> sevenDayAverage(List<Point> points) {
  final result = <Point>[];
  var from = 0;
  for (final (i, p) in points.indexed) {
    while (daysBetween(points[from].day, p.day) >= 7) {
      from++;
    }
    var sum = 0.0;
    for (var j = from; j <= i; j++) {
      sum += points[j].value;
    }
    result.add((day: p.day, value: sum / (i - from + 1)));
  }
  return result;
}

enum BestMeasure { oneRepMax, reps, seconds }

/// The best set of each day for one exercise: by estimated 1RM, by time, or
/// by reps when nothing counts for strength.
(BestMeasure, List<(Point, TrainingType)>) dailyBest(
  List<SetFact> sets,
  List<Point> weights,
) {
  (BestMeasure, List<(Point, TrainingType)>) by(
    BestMeasure measure,
    double? Function(SetFact) value,
  ) {
    final days = <DateTime, (Point, TrainingType)>{};
    for (final s in sets) {
      final v = value(s);
      if (v == null || v <= (days[s.day]?.$1.value ?? 0)) continue;
      days[s.day] = ((day: s.day, value: v), s.training);
    }
    return (measure, [for (final d in days.keys.toList()..sort()) days[d]!]);
  }

  if (sets.any((s) => s.exerciseType == ExerciseType.time)) {
    return by(BestMeasure.seconds, (s) => s.seconds?.toDouble());
  }
  final strength = by(
    BestMeasure.oneRepMax,
    (s) => estimatedStrength(
      s,
      s.exerciseType == ExerciseType.bodyweight
          ? weightNear(weights, s.day)
          : null,
    ),
  );
  return strength.$2.isNotEmpty
      ? strength
      : by(BestMeasure.reps, (s) => s.reps?.toDouble());
}

/// Round axis limits and steps around the values, with 2 to 5 steps.
({double min, double max, double step}) axisScale(
  Iterable<double> values, {
  bool fromZero = false,
}) {
  var low = values.reduce(min), high = values.reduce(max);
  if (fromZero) low = min(0, low);
  if (high - low < 1e-9) high = low + 1;
  final raw = (high - low) / 4;
  final unit = pow(10, (log(raw) / ln10).floor()).toDouble();
  final step = [1, 2, 5, 10].map((f) => f * unit).firstWhere((s) => s >= raw);
  return (
    min: (low / step + 1e-9).floor() * step,
    max: (high / step - 1e-9).ceil() * step,
    step: step,
  );
}

/// One number per week, from the first trained week to [until]. A week without
/// training counts as 0, but has no average kg.
List<Point> weekly(
  Iterable<SetFact> sets,
  WeeklyMetric metric,
  DateTime until,
) {
  final byWeek = <DateTime, List<SetFact>>{};
  final mondays = <DateTime, DateTime>{};
  for (final s in sets) {
    final monday = mondays[s.day] ??= weekOf(s.day);
    (byWeek[monday] ??= []).add(s);
  }
  if (byWeek.isEmpty) return const [];
  final first = byWeek.keys.reduce((a, b) => a.isBefore(b) ? a : b);
  final result = <Point>[];
  for (var w = first; !w.isAfter(weekOf(until)); w = _nextWeek(w)) {
    final facts = byWeek[w] ?? const <SetFact>[];
    if (metric == WeeklyMetric.averageKg) {
      // Per rep, so that a light set with few reps doesn't pull it down.
      var kg = 0.0, reps = 0;
      for (final s in facts) {
        if ((s.kg ?? 0) <= 0 || (s.reps ?? 0) <= 0) continue;
        kg += s.kg! * s.reps!;
        reps += s.reps!;
      }
      if (reps > 0) result.add((day: w, value: kg / reps));
      continue;
    }
    final value = switch (metric) {
      WeeklyMetric.workouts =>
        facts.map((s) => s.workoutId).toSet().length.toDouble(),
      WeeklyMetric.sets => facts.length.toDouble(),
      WeeklyMetric.reps => facts.fold(0.0, (n, s) => n + (s.reps ?? 0)),
      _ => facts.fold(0.0, (n, s) => n + (s.kg ?? 0) * (s.reps ?? 0)),
    };
    result.add((day: w, value: value));
  }
  return result;
}

/// Straight line through [points] by least squares: value on the first day
/// and change per day. Null with fewer than 2 different days.
({double start, double perDay})? trendLine(List<Point> points) {
  if (points.length < 2) return null;
  final first = points.first.day;
  final xs = [for (final p in points) daysBetween(first, p.day).toDouble()];
  final mx = xs.reduce((a, b) => a + b) / xs.length;
  final my = points.fold(0.0, (sum, p) => sum + p.value) / points.length;
  var xy = 0.0, xx = 0.0;
  for (final (i, p) in points.indexed) {
    xy += (xs[i] - mx) * (p.value - my);
    xx += (xs[i] - mx) * (xs[i] - mx);
  }
  if (xx == 0) return null;
  final slope = xy / xx;
  return (start: my - slope * mx, perDay: slope);
}

/// The day [target] would be reached at the pace of the last 8 weeks, or null
/// when there is too little data (5 points over 3 weeks), the trend goes the
/// other way, or it would take over a year.
DateTime? forecast(List<Point> points, double target, DateTime today) {
  final recent = [
    for (final p in points)
      if (daysBetween(p.day, today) <= 56) p,
  ];
  if (recent.length < 5 ||
      daysBetween(recent.first.day, recent.last.day) < 21) {
    return null;
  }
  final perDay = trendLine(recent)!.perDay;
  final left = target - recent.last.value;
  if (left == 0 || perDay == 0 || left.sign != perDay.sign) return null;
  final days = (left / perDay).ceil();
  return days > 365
      ? null
      : DateTime(today.year, today.month, today.day + days);
}

/// Workouts in the week of [today].
int workoutsThisWeek(Iterable<DateTime> workouts, DateTime today) =>
    workouts.where((d) => weekOf(d) == weekOf(today)).length;

/// Weeks in a row with at least [perWeek] workouts. The current week counts
/// once it has enough, and doesn't break the streak before it is over.
int weekStreak(Iterable<DateTime> workouts, int perWeek, DateTime today) {
  final counts = <DateTime, int>{};
  for (final d in workouts) {
    counts.update(weekOf(d), (n) => n + 1, ifAbsent: () => 1);
  }
  bool enough(DateTime w) => (counts[w] ?? 0) >= perWeek;
  DateTime before(DateTime w) => DateTime(w.year, w.month, w.day - 7);
  final current = weekOf(today);
  var streak = enough(current) ? 1 : 0;
  for (var w = before(current); enough(w); w = before(w)) {
    streak++;
  }
  return streak;
}

enum GoalMeasure { oneRepMax, reps, kg, workouts, protein, kcal }

/// How far a goal is. [fraction] is 0-1; [current] is null without data.
class GoalProgress {
  final GoalMeasure measure;
  final double? current;
  final double target;
  final double fraction;
  final DateTime? projected;
  const GoalProgress(
    this.measure,
    this.current,
    this.target,
    this.fraction, {
    this.projected,
  });

  bool get reached => fraction >= 1;
}

/// Strength goals are measured by estimated 1RM; others, and bodyweight
/// exercises, by the most reps with the target kg or more.
GoalProgress strengthGoal({
  required List<SetFact> sets,
  required ExerciseType exerciseType,
  required double kg,
  required int reps,
  required TrainingType? training,
  required DateTime today,
}) {
  final goal = estimatedOneRepMax(kg, reps);
  final byMax =
      exerciseType == ExerciseType.weightReps &&
      goal != null &&
      (training == null || training == TrainingType.strength);
  if (!byMax) {
    var best = 0;
    for (final s in sets) {
      if ((s.kg ?? 0) >= kg) best = max(best, s.reps ?? 0);
    }
    return GoalProgress(
      GoalMeasure.reps,
      best == 0 ? null : best.toDouble(),
      reps.toDouble(),
      min(1, best / reps),
    );
  }
  final days = <DateTime, double>{};
  for (final s in sets) {
    final value = estimatedStrength(s, null);
    if (value != null) days[s.day] = max(days[s.day] ?? 0, value);
  }
  if (days.isEmpty) return GoalProgress(GoalMeasure.oneRepMax, null, goal, 0);
  final points = [
    for (final d in days.keys.toList()..sort()) (day: d, value: days[d]!),
  ];
  final best = days.values.reduce(max);
  // A rounding difference must not keep a lifted goal at 99.9%.
  final reached = best >= goal - 0.001;
  return GoalProgress(
    GoalMeasure.oneRepMax,
    best,
    goal,
    reached ? 1 : best / goal,
    projected: reached ? null : forecast(points, goal, today),
  );
}

GoalProgress weightGoal({
  required List<Point> weights,
  required double start,
  required double target,
  required DateTime today,
}) {
  if (weights.isEmpty) return GoalProgress(GoalMeasure.kg, null, target, 0);
  final averages = sevenDayAverage(weights);
  final now = averages.last.value;
  final reached = target >= start ? now >= target : now <= target;
  final fraction = reached
      ? 1.0
      : target == start
      ? 0.0
      : ((now - start) / (target - start)).clamp(0.0, 0.999);
  return GoalProgress(
    GoalMeasure.kg,
    now,
    target,
    fraction,
    projected: reached ? null : forecast(averages, target, today),
  );
}

double bmi(double kg, double cm) => kg / pow(cm / 100, 2);
