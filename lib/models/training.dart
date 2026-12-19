/// Chosen by the user for each exercise; never guessed from the reps.
enum TrainingType { strength, hypertrophy, endurance }

enum ExerciseType {
  weightReps,

  /// Body weight with optional added kg.
  bodyweight,
  time,
}

enum MuscleGroup {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  quads,
  hamstrings,
  glutes,
  calves,
  core,
  fullBody,
}

/// What a person types for one set.
class SetValues {
  final double? kg;
  final int? reps;
  final int? seconds;
  final bool warmup;
  const SetValues({this.kg, this.reps, this.seconds, this.warmup = false});
}

/// Suggested reps of a training type; no [max] means "or more".
class RepRange {
  final int min;
  final int? max;
  const RepRange(this.min, this.max);

  static const defaults = {
    TrainingType.strength: RepRange(3, 6),
    TrainingType.hypertrophy: RepRange(8, 12),
    TrainingType.endurance: RepRange(12, null),
  };

  String get label => max == null
      ? '$min+'
      : max == min
      ? '$min'
      : '$min–$max';
}
