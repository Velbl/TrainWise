import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/utils/progress.dart';

void main() {
  // A Monday.
  final monday = DateTime(2026, 1, 5);
  DateTime week(int n) => DateTime(2026, 1, 5 + 7 * n);
  DateTime day(int n) => DateTime(2026, 1, 5 + n);

  SetFact fact(
    DateTime day, {
    double? kg = 80,
    int? reps = 8,
    String exercise = 'bench',
    String? workout,
    ExerciseType type = ExerciseType.weightReps,
    TrainingType training = TrainingType.hypertrophy,
  }) => SetFact(
    workoutId: workout ?? dayKey(day),
    exerciseId: exercise,
    day: day,
    exerciseType: type,
    muscle: MuscleGroup.chest,
    training: training,
    kg: kg,
    reps: reps,
  );

  List<double> values(List<Point> points) => [
    for (final p in points) double.parse(p.value.toStringAsFixed(3)),
  ];

  test('days and weeks are calendar days, also over a clock change', () {
    expect(weekOf(DateTime(2026, 1, 11, 23, 59)), monday);
    expect(weekOf(DateTime(2026, 1, 12)), week(1));
    expect(dayFromKey(dayKey(DateTime(2026, 3, 9, 22))), DateTime(2026, 3, 9));
    expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
    expect(daysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
  });

  group('overall strength', () {
    test('moves by the average relative change, not by kg', () {
      final trend = strengthTrend({
        'squat': {week(0): 200, week(1): 200},
        'curl': {week(0): 20, week(1): 24.2},
      });
      // Geometric mean of x1 and x1.21.
      expect(values(trend), [100, 110]);
    });

    test('up and back down leaves no gain', () {
      final trend = strengthTrend({
        'a': {week(0): 100, week(1): 125, week(2): 100},
        'b': {week(0): 50, week(1): 40, week(2): 50},
      });
      expect(values(trend).last, 100);
    });

    test('a new or dropped exercise causes no jump', () {
      final trend = strengthTrend({
        'a': {for (var i = 0; i < 4; i++) week(i): 100},
        'new': {week(2): 300, week(3): 300},
        'gone': {week(0): 10},
      });
      expect(values(trend), [100, 100, 100, 100]);
    });

    test('a skipped exercise is held for 4 weeks, then starts fresh', () {
      List<double> after(int gap) => values(
        strengthTrend({
          'a': {for (var i = 0; i <= gap; i++) week(i): 100},
          'b': {week(0): 100, week(gap): 121},
        }),
      );
      expect(after(5).last, 110);
      expect(after(6).last, 100);
    });

    test('uses the best set of the week; endurance never counts', () {
      final best = weeklyBest([
        fact(day(0), kg: 80, reps: 1),
        fact(day(2), kg: 90, reps: 1),
        fact(day(3), kg: 60, reps: 12, training: TrainingType.endurance),
        fact(day(7), kg: 50, reps: 12, training: TrainingType.endurance),
      ], const []);
      expect(best, {
        'bench': {monday: 90.0},
      });
    });

    test('bodyweight exercises include the body, if it was weighed', () {
      final sets = [
        fact(day(1), kg: 10, reps: 1, type: ExerciseType.bodyweight),
      ];
      expect(weeklyBest(sets, const []), isEmpty);
      final weights = [
        (day: day(-30), value: 90.0),
        (day: day(3), value: 80.0),
      ];
      expect(weeklyBest(sets, weights)['bench']![monday], 90);
    });

    test('the change is counted from the first shown week', () {
      final points = [
        (day: week(0), value: 100.0),
        (day: week(1), value: 110.0),
        (day: week(2), value: 121.0),
      ];
      expect(values(changeSince(points, null)), [0, 10, 21]);
      expect(values(changeSince(points, week(1))), [0, 10]);
      expect(changeSince(points, week(9)), isEmpty);
    });
  });

  test('the nearest weight, before or after the day', () {
    final weights = [
      (day: day(0), value: 80.0),
      (day: day(10), value: 81.0),
      (day: day(20), value: 82.0),
    ];
    double? at(int n) => weightNear(weights, day(n));
    expect([at(-5), at(0), at(4), at(5), at(6)], [80, 80, 80, 80, 81]);
    expect([at(10), at(16), at(20), at(99)], [81, 82, 82, 82]);
    expect(weightNear(const [], monday), isNull);
  });

  test('the best set of each day, by what fits the exercise', () {
    final (measure, days) = dailyBest([
      fact(day(0), kg: 80, reps: 1),
      fact(day(0), kg: 90, reps: 1, training: TrainingType.strength),
      fact(day(1), kg: 30, reps: 20, training: TrainingType.endurance),
    ], const []);
    expect(measure, BestMeasure.oneRepMax);
    expect(days.single.$1.value, 90);
    expect(days.single.$2, TrainingType.strength);
    final (reps, _) = dailyBest([
      fact(day(1), kg: 30, reps: 20, training: TrainingType.endurance),
    ], const []);
    expect(reps, BestMeasure.reps);
  });

  test('chart axes have round steps and contain every value', () {
    for (final values in [
      [81.2, 84.9],
      [0.0, 4613.0],
      [-1.7, 3.1],
      [5.0, 5.0],
      [0.0],
    ]) {
      final s = axisScale(values);
      expect(s.min, lessThanOrEqualTo(values.reduce(min)));
      expect(s.max, greaterThanOrEqualTo(values.reduce(max)));
      expect((s.max - s.min) / s.step, inInclusiveRange(1, 6));
    }
    expect(axisScale([2, 3], fromZero: true).min, 0);
  });

  test('the 7-day average uses only logged days', () {
    final points = [
      (day: day(0), value: 80.0),
      (day: day(6), value: 82.0),
      (day: day(7), value: 84.0),
      (day: day(30), value: 90.0),
    ];
    expect(values(sevenDayAverage(points)), [80, 81, 83, 90]);
  });

  test('weekly numbers: a missed week is 0 but has no average kg', () {
    final sets = [
      fact(day(0), kg: 100, reps: 5),
      fact(day(0), kg: 50, reps: 15),
      fact(day(2), kg: null, reps: 10),
      fact(day(14), kg: 60, reps: 10),
    ];
    List<double> of(WeeklyMetric m) => values(weekly(sets, m, day(15)));
    expect(of(WeeklyMetric.workouts), [2, 0, 1]);
    expect(of(WeeklyMetric.sets), [3, 0, 1]);
    expect(of(WeeklyMetric.reps), [30, 0, 10]);
    expect(of(WeeklyMetric.volume), [1250, 0, 600]);
    expect(of(WeeklyMetric.averageKg), [62.5, 60]);
    expect(weekly(const [], WeeklyMetric.sets, monday), isEmpty);
  });

  group('forecast', () {
    List<Point> line(int n, double start, double perDay, {int step = 5}) => [
      for (var i = 0; i < n; i++)
        (day: day(i * step), value: start + perDay * i * step),
    ];

    test('follows a steady trend', () {
      final points = line(6, 90, -0.1); // 87.5 on day 25
      expect(forecast(points, 85, day(25)), day(50));
    });

    test('stays silent without enough data or in the wrong direction', () {
      expect(forecast(line(4, 90, -0.1, step: 10), 85, day(30)), isNull);
      expect(forecast(line(6, 90, -0.1, step: 2), 85, day(10)), isNull);
      expect(forecast(line(6, 90, 0.1), 85, day(25)), isNull);
      expect(forecast(line(6, 90, 0), 85, day(25)), isNull);
      expect(forecast(line(6, 90, -0.001), 85, day(25)), isNull);
      // All of it is old.
      expect(forecast(line(6, 90, -0.1), 85, day(200)), isNull);
    });
  });

  group('streak', () {
    final workouts = [
      for (var w = 0; w < 4; w++) ...[week(w), DateTime(2026, 1, 7 + 7 * w)],
    ];

    test('the current week only counts once it has enough', () {
      expect(weekStreak(workouts, 2, DateTime(2026, 2, 3)), 4);
      expect(
        weekStreak([...workouts, week(4), week(4)], 2, DateTime(2026, 2, 3)),
        5,
      );
    });

    test('a week with too few breaks it', () {
      expect(weekStreak(workouts, 3, DateTime(2026, 2, 3)), 0);
      expect(weekStreak(workouts, 2, DateTime(2026, 2, 10)), 0);
      expect(workoutsThisWeek(workouts, DateTime(2026, 1, 28)), 2);
    });
  });

  group('goals', () {
    GoalProgress strength(
      List<SetFact> sets, {
      double kg = 100,
      int reps = 5,
      TrainingType? training = TrainingType.strength,
      ExerciseType type = ExerciseType.weightReps,
    }) => strengthGoal(
      sets: sets,
      exerciseType: type,
      kg: kg,
      reps: reps,
      training: training,
      today: monday,
    );

    test('strength compares estimated 1RM', () {
      final p = strength([fact(monday, kg: 90, reps: 5)]);
      expect(p.measure, GoalMeasure.oneRepMax);
      expect(p.fraction, closeTo(0.9, 0.001));
      expect(strength([fact(monday, kg: 100, reps: 5)]).reached, isTrue);
      expect(strength(const []).current, isNull);
    });

    test('other types count reps at the target kg or more', () {
      final p = strength(
        [
          fact(monday, kg: 60, reps: 20),
          fact(monday, kg: 70, reps: 9),
          fact(monday, kg: 75, reps: 8),
        ],
        kg: 70,
        reps: 12,
        training: TrainingType.hypertrophy,
      );
      expect((p.measure, p.current), (GoalMeasure.reps, 9));
      expect(p.fraction, 0.75);
    });

    test('bodyweight goals count reps at that added kg', () {
      final p = strength(
        [
          fact(monday, kg: 0, reps: 12, type: ExerciseType.bodyweight),
          fact(monday, kg: 10, reps: 6, type: ExerciseType.bodyweight),
        ],
        kg: 10,
        reps: 8,
        type: ExerciseType.bodyweight,
      );
      expect((p.current, p.fraction), (6, 0.75));
    });

    test('body weight works both ways and by the average', () {
      GoalProgress weight(double now, double start, double target) =>
          weightGoal(
            weights: [(day: monday, value: now)],
            start: start,
            target: target,
            today: monday,
          );
      expect(weight(85, 90, 80).fraction, 0.5);
      expect(weight(80, 90, 80).reached, isTrue);
      expect(weight(92, 90, 80).fraction, 0);
      expect(weight(75, 70, 80).fraction, 0.5);
      expect(weight(81, 70, 80).reached, isTrue);
      final noisy = weightGoal(
        weights: [(day: day(0), value: 82.0), (day: day(1), value: 79.0)],
        start: 90,
        target: 80,
        today: day(1),
      );
      expect((noisy.current, noisy.reached), (80.5, false));
    });
  });

  test('BMI', () => expect(bmi(81, 180), closeTo(25, 0.001)));
}
