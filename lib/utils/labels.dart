import '../data/food_catalog.dart';
import '../l10n/app_localizations.dart';
import '../models/food.dart';
import '../models/progress.dart';
import '../models/training.dart';
import '../utils/strength.dart';
import 'format.dart';
import 'progress.dart';

/// Names of fixed choices and values in the user's language.
extension Labels on AppLocalizations {
  String get _language => localeName.split('_').first;

  String trainingType(TrainingType t) => switch (t) {
    TrainingType.strength => typeStrength,
    TrainingType.hypertrophy => typeHypertrophy,
    TrainingType.endurance => typeEndurance,
  };

  String foodCategory(FoodCategory c) => switch (c) {
    FoodCategory.meals => foodMeals,
    FoodCategory.meat => foodMeat,
    FoodCategory.fish => foodFish,
    FoodCategory.eggsDairy => foodEggsDairy,
    FoodCategory.grains => foodGrains,
    FoodCategory.vegetables => foodVegetables,
    FoodCategory.fruit => foodFruit,
    FoodCategory.legumesNuts => foodLegumesNuts,
    FoodCategory.other => foodOther,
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

  /// With at most one decimal, for calculated values.
  String rounded(num value) => formatNumber(value, _language, decimals: 1);

  /// "+1.5", "−2" or "0".
  String signed(num value, {int decimals = 1}) {
    final text = formatNumber(value.abs(), _language, decimals: decimals);
    if (text == '0') return text;
    return value > 0 ? '+$text' : '\u2212$text';
  }

  String foodState(FoodState s) => switch (s) {
    FoodState.raw => stateRaw,
    FoodState.cooked => stateCooked,
    FoodState.ready => stateReady,
  };

  /// Short, after a number.
  String unit(FoodUnit u) => switch (u) {
    FoodUnit.g => 'g',
    FoodUnit.ml => 'ml',
    FoodUnit.piece => pieceShort,
  };

  String unitName(FoodUnit u) => switch (u) {
    FoodUnit.g => unitGrams,
    FoodUnit.ml => unitMl,
    FoodUnit.piece => unitPieces,
  };

  String amount(double value, FoodUnit? u) =>
      '${number(value)} ${unit(u ?? FoodUnit.g)}';

  String metric(BodyMetric m) => switch (m) {
    BodyMetric.weight => bodyWeight,
    BodyMetric.bodyFat => bodyFat,
    BodyMetric.fatMass => fatMass,
    BodyMetric.muscle => muscleMass,
    BodyMetric.water => bodyWater,
    BodyMetric.metabolism => metabolism,
    BodyMetric.waist => waist,
    BodyMetric.chest => muscleChest,
    BodyMetric.arm => arm,
    BodyMetric.thigh => thigh,
    BodyMetric.height => height,
  };

  String weeklyMetric(WeeklyMetric m) => switch (m) {
    WeeklyMetric.workouts => workoutsMetric,
    WeeklyMetric.sets => targetSets,
    WeeklyMetric.reps => repsMetric,
    WeeklyMetric.volume => volumeMetric,
    WeeklyMetric.averageKg => averageKg,
  };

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
