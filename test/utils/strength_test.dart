import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/utils/strength.dart';

void main() {
  SetValues s(double kg, int reps, {bool warmup = false}) =>
      SetValues(kg: kg, reps: reps, warmup: warmup);

  test('estimated 1RM: Epley for 2-12 reps, the lifted kg for one', () {
    expect(estimatedOneRepMax(100, 1), 100);
    expect(estimatedOneRepMax(90, 5), closeTo(105, 0.001));
    expect(estimatedOneRepMax(60, 12), closeTo(84, 0.001));
    for (final (kg, reps) in [(60.0, 13), (60.0, 0), (0.0, 5)]) {
      expect(estimatedOneRepMax(kg, reps), isNull);
    }
    expect(estimatedOneRepMax(null, 5), isNull);
    expect(estimatedOneRepMax(60, null), isNull);
  });

  test('warm-ups and endurance sets say nothing about strength', () {
    expect(countsForStrength(TrainingType.strength, warmup: false), isTrue);
    expect(countsForStrength(TrainingType.hypertrophy, warmup: false), isTrue);
    expect(countsForStrength(TrainingType.endurance, warmup: false), isFalse);
    expect(countsForStrength(TrainingType.strength, warmup: true), isFalse);
  });

  test('volume leaves out warm-ups and sets without kg', () {
    expect(
      volume([
        s(80, 8),
        s(40, 10, warmup: true),
        const SetValues(seconds: 60),
        const SetValues(reps: 10),
      ]),
      640,
    );
  });

  group('records', () {
    test('the first workout is a baseline, not a record', () {
      expect(findRecord(ExerciseType.weightReps, [s(80, 8)], []), isNull);
    });

    test('weight: a higher estimated 1RM, not merely more kg', () {
      const type = ExerciseType.weightReps;
      final r = findRecord(type, [s(80, 8), s(82.5, 8)], [s(80, 8)])!;
      expect(r.kind, RecordKind.oneRepMax);
      expect(r.value, closeTo(104.5, 0.01));
      expect(r.previous, closeTo(101.33, 0.01));
      expect(findRecord(type, [s(85, 3)], [s(80, 8)]), isNull);
      expect(findRecord(type, [s(80, 8)], [s(80, 8)]), isNull);
    });

    test('bodyweight: more reps at that added kg or more', () {
      const type = ExerciseType.bodyweight;
      final before = [s(0, 12), s(10, 6)];
      expect(findRecord(type, [s(0, 13)], before)!.value, 13);
      expect(findRecord(type, [s(0, 12)], before), isNull);
      expect(findRecord(type, [s(5, 6)], before), isNull);
      final heavier = findRecord(type, [s(0, 13), s(5, 7)], before)!;
      expect((heavier.kg, heavier.value), (5, 7));
    });

    test('time: longer than ever', () {
      const before = [SetValues(seconds: 60)];
      expect(
        findRecord(ExerciseType.time, [
          const SetValues(seconds: 75),
        ], before)!.value,
        75,
      );
      expect(
        findRecord(ExerciseType.time, [const SetValues(seconds: 60)], before),
        isNull,
      );
    });
  });
}
