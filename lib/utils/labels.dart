import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../utils/strength.dart';
import 'format.dart';

/// Names of fixed choices and values in the user's language.
extension Labels on AppLocalizations {
  String get _language => localeName.split('_').first;

  String trainingType(TrainingType t) => switch (t) {
    TrainingType.strength => typeStrength,
    TrainingType.hypertrophy => typeHypertrophy,
    TrainingType.endurance => typeEndurance,
  };

  String muscle(MuscleGroup m) => switch (m) {
    MuscleGroup.chest => muscleChest,
    MuscleGroup.back => muscleBack,
    MuscleGroup.shoulders => muscleShoulders,
    MuscleGroup.biceps => muscleBiceps,
    MuscleGroup.triceps => muscleTriceps,
    MuscleGroup.forearms => muscleForearms,
    MuscleGroup.quads => muscleQuads,
    MuscleGroup.hamstrings => muscleHamstrings,
    MuscleGroup.glutes => muscleGlutes,
    MuscleGroup.calves => muscleCalves,
    MuscleGroup.core => muscleCore,
    MuscleGroup.fullBody => muscleFullBody,
  };

  String exerciseType(ExerciseType t) => switch (t) {
    ExerciseType.weightReps => kindWeightReps,
    ExerciseType.bodyweight => kindBodyweight,
    ExerciseType.time => kindTime,
  };

  String number(num value) => formatNumber(value, _language);
  String whole(num value) => formatWhole(value, _language);

  /// "82.5", for bodyweight exercises "+10" or "BW".
  String weight(ExerciseType type, double? kg) {
    if (type != ExerciseType.bodyweight) return kg == null ? '–' : number(kg);
    return kg == null || kg == 0 ? bodyweightShort : '+${number(kg)}';
  }

  /// "82.5 × 8", "BW × 12" or "1:30".
  String setText(ExerciseType type, SetValues s) => type == ExerciseType.time
      ? formatSeconds(s.seconds ?? 0)
      : '${weight(type, s.kg)} × ${s.reps ?? '–'}';

  String length(Duration d) => d.inMinutes < 60
      ? minutes(d.inMinutes)
      : hoursMinutes(d.inHours, d.inMinutes % 60);

  String record(PersonalRecord r) => switch (r.kind) {
    RecordKind.oneRepMax => recordOneRepMax(
      formatNumber(r.value, _language, decimals: 1),
      formatNumber(r.previous!, _language, decimals: 1),
    ),
    RecordKind.seconds => recordTime(
      formatSeconds(r.value.round()),
      formatSeconds(r.previous!.round()),
    ),
    RecordKind.reps =>
      (r.kg ?? 0) == 0
          ? recordReps(number(r.value))
          : recordRepsAdded(number(r.value), number(r.kg!)),
  };
}
