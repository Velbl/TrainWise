import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/training_repository.dart';

/// Invented data: [weeks] weeks with two routines and a slowly falling weight.
Future<void> fillSample(TwDatabase db, {int weeks = 16}) async {
  var now = DateTime.now();
  final today = now;
  final repo = TrainingRepository(db, clock: () => now);
  final progress = ProgressRepository(db, repo, clock: () => now);
  final routines = <String>[];
  for (final (name, exercises) in [
    ('Push', [('Bench press', TrainingType.strength), ('Dips', null)]),
    (
      'Legs',
      [
        ('Squat', null),
        ('Plank', null),
        ('Lateral raise', TrainingType.endurance),
      ],
    ),
  ]) {
    final id = await repo.createRoutine(name);
    routines.add(id);
    for (final (exercise, type) in exercises) {
      final row = await repo.addFromCatalog(CatalogExercise.byName(exercise)!);
      await repo.saveExercise(
        type == null ? row : row.copyWith(defaultTrainingType: type),
      );
      await repo.addRoutineExercise(
        id,
        (await repo.exercises()).firstWhere((e) => e.id == row.id),
      );
    }
  }
  for (var week = weeks; week >= 0; week--) {
    final done = weeks - week;
    for (final (i, routine) in routines.indexed) {
      now = DateTime(
        today.year,
        today.month,
        today.day - week * 7 - (i == 0 ? 3 : 0),
        8,
      );
      final id = await repo.startWorkout(routineId: routine);
      for (final item in (await repo.workout(id))!.items) {
        final base = switch (item.exercise.nameEn) {
          'Bench press' => 80.0,
          'Squat' => 100.0,
          'Lateral raise' => 8.0,
          _ => 0.0,
        };
        for (final s in item.sets) {
          await repo.updateSet(
            s.id,
            item.exercise.type == ExerciseType.time
                ? SetValues(seconds: 40 + done)
                : SetValues(
                    kg: base == 0 ? 0 : base + (done % 4) + done / 2,
                    reps: item.row.trainingType == TrainingType.endurance
                        ? 18
                        : 6,
                  ),
            done: true,
          );
        }
      }
      await repo.finishWorkout(id);
      await progress.saveBody(now, {
        BodyMetric.weight: 86 - done * 0.25 + (done % 3) * 0.4 - i * 0.1,
      });
    }
  }
  now = today;
}
