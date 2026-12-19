import '../models/training.dart';

/// Estimated one-rep max by Epley, or null when the set says too little:
/// only 1-12 reps count. One rep is the lifted weight itself.
double? estimatedOneRepMax(double? kg, int? reps) {
  if (kg == null || reps == null || kg <= 0 || reps < 1 || reps > 12) {
    return null;
  }
  return reps == 1 ? kg : kg * (1 + reps / 30);
}

/// Whether a set counts towards estimated strength: light sets with many reps
/// would mislead.
bool countsForStrength(TrainingType type, {required bool warmup}) =>
    !warmup && type != TrainingType.endurance;

double volume(Iterable<SetValues> sets) => sets
    .where((s) => !s.warmup)
    .fold(0, (sum, s) => sum + (s.kg ?? 0) * (s.reps ?? 0));

enum RecordKind { oneRepMax, reps, seconds }

/// A personal record: [value] is kg, reps or seconds by [kind].
class PersonalRecord {
  final RecordKind kind;
  final double value;

  /// The earlier best, for [RecordKind.oneRepMax] and [RecordKind.seconds].
  final double? previous;

  /// Added weight of a bodyweight record.
  final double? kg;
  const PersonalRecord(this.kind, this.value, {this.previous, this.kg});
}

/// The best new record among [today]'s sets compared with all [before], or
/// null. The first workout with an exercise sets the baseline, not a record.
///
/// [today] and [before] hold only sets that count (see [countsForStrength]).
PersonalRecord? findRecord(
  ExerciseType type,
  List<SetValues> today,
  List<SetValues> before,
) {
  if (today.isEmpty || before.isEmpty) return null;
  switch (type) {
    case ExerciseType.weightReps:
      double best(List<SetValues> sets) => sets
          .map((s) => estimatedOneRepMax(s.kg, s.reps) ?? 0)
          .fold(0, (a, b) => a > b ? a : b);
      final now = best(today), old = best(before);
      return old > 0 && now > old + 0.001
          ? PersonalRecord(RecordKind.oneRepMax, now, previous: old)
          : null;
    case ExerciseType.time:
      int best(List<SetValues> sets) =>
          sets.map((s) => s.seconds ?? 0).fold(0, (a, b) => a > b ? a : b);
      final now = best(today), old = best(before);
      return old > 0 && now > old
          ? PersonalRecord(
              RecordKind.seconds,
              now.toDouble(),
              previous: old.toDouble(),
            )
          : null;
    case ExerciseType.bodyweight:
      // More reps than ever with that added weight or more.
      PersonalRecord? record;
      for (final s in today) {
        final kg = s.kg ?? 0, reps = s.reps ?? 0;
        if (reps < 1) continue;
        final beaten = before.every(
          (b) => (b.kg ?? 0) < kg || (b.reps ?? 0) < reps,
        );
        final better =
            record == null ||
            kg > record.kg! ||
            (kg == record.kg && reps > record.value);
        if (beaten && better) {
          record = PersonalRecord(RecordKind.reps, reps.toDouble(), kg: kg);
        }
      }
      return record;
  }
}
