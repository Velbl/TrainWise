/// Built-in pictures, found through the exercise's catalog id.
///
/// All come from wger (https://wger.de) under CC BY-SA; each was resized to
/// 400 px and saved as WebP, nothing else was changed. The credits are shown
/// next to the picture and listed in `docs/picture-credits.md`.
/// Add a picture: put `assets/exercises/<id>.webp` there, add a line here and
/// a row in the credits file. Check it by eye first.
class ExercisePicture {
  final String asset;
  final String author;
  final String license;
  final String licenseUrl;

  /// The picture's page on wger.
  final String sourceUrl;

  const ExercisePicture._(
    String id,
    this.author,
    this.license,
    this.licenseUrl,
    int wgerId,
  ) : asset = 'assets/exercises/$id.webp',
      sourceUrl = 'https://wger.de/en/exercise/$wgerId/view';

  /// The picture of a built-in exercise, or null if it has none.
  static ExercisePicture? of(String? catalogId) => exercisePictures[catalogId];
}

const _by3 = 'https://creativecommons.org/licenses/by-sa/3.0/';
const _by4 = 'https://creativecommons.org/licenses/by-sa/4.0/';

const exercisePictures = <String, ExercisePicture>{
  'barbell_curl': ExercisePicture._(
    'barbell_curl',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    91,
  ),
  'barbell_row': ExercisePicture._(
    'barbell_row',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    83,
  ),
  'bench_dips': ExercisePicture._(
    'bench_dips',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    197,
  ),
  'bench_press': ExercisePicture._(
    'bench_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    73,
  ),
  'cable_crossover': ExercisePicture._(
    'cable_crossover',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    323,
  ),
  'cable_curl': ExercisePicture._(
    'cable_curl',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    95,
  ),
  'chin_up': ExercisePicture._(
    'chin_up',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    152,
  ),
  'close_grip_bench_press': ExercisePicture._(
    'close_grip_bench_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    76,
  ),
  'decline_bench_press': ExercisePicture._(
    'decline_bench_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    185,
  ),
  'dumbbell_bench_press': ExercisePicture._(
    'dumbbell_bench_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    75,
  ),
  'dumbbell_curl': ExercisePicture._(
    'dumbbell_curl',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    92,
  ),
  'dumbbell_fly': ExercisePicture._(
    'dumbbell_fly',
    'cshep442',
    'CC BY-SA 4.0',
    _by4,
    238,
  ),
  'dumbbell_shoulder_press': ExercisePicture._(
    'dumbbell_shoulder_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    567,
  ),
  'front_raise': ExercisePicture._(
    'front_raise',
    'philip',
    'CC BY-SA 4.0',
    _by4,
    256,
  ),
  'front_squat': ExercisePicture._(
    'front_squat',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    257,
  ),
  'good_morning': ExercisePicture._(
    'good_morning',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    1392,
  ),
  'hammer_curl': ExercisePicture._(
    'hammer_curl',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    272,
  ),
  'incline_bench_press': ExercisePicture._(
    'incline_bench_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    538,
  ),
  'incline_dumbbell_press': ExercisePicture._(
    'incline_dumbbell_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    537,
  ),
  'lateral_raise': ExercisePicture._(
    'lateral_raise',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    348,
  ),
  'leg_press': ExercisePicture._(
    'leg_press',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    375,
  ),
  'lying_leg_raise': ExercisePicture._(
    'lying_leg_raise',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    377,
  ),
  'machine_shoulder_press': ExercisePicture._(
    'machine_shoulder_press',
    'wger.de',
    'CC BY-SA 3.0',
    _by3,
    543,
  ),
  'pec_deck': ExercisePicture._(
    'pec_deck',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    135,
  ),
  'preacher_curl': ExercisePicture._(
    'preacher_curl',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    465,
  ),
  'pull_up': ExercisePicture._('pull_up', 'Imobard', 'CC BY-SA 4.0', _by4, 475),
  'rear_delt_fly': ExercisePicture._(
    'rear_delt_fly',
    'cshep442',
    'CC BY-SA 4.0',
    _by4,
    822,
  ),
  'shrug': ExercisePicture._('shrug', 'Everkinetic', 'CC BY-SA 3.0', _by3, 571),
  'skull_crusher': ExercisePicture._(
    'skull_crusher',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    246,
  ),
  't_bar_row': ExercisePicture._(
    't_bar_row',
    'Everkinetic',
    'CC BY-SA 3.0',
    _by3,
    513,
  ),
  'upright_row': ExercisePicture._(
    'upright_row',
    'cshep442',
    'CC BY-SA 4.0',
    _by4,
    694,
  ),
};
