import '../models/training.dart';
import '../utils/format.dart';

/// A common exercise with its names in both languages.
class CatalogExercise {
  /// Stored with the user's exercise; never change one.
  final String id;
  final String en;
  final String sr;
  final MuscleGroup muscle;
  final ExerciseType type;
  final double step;

  /// Other names people type, in any language.
  final List<String> aliases;

  const CatalogExercise(
    this.id,
    this.en,
    this.sr,
    this.muscle, {
    this.type = ExerciseType.weightReps,
    this.step = 2.5,
    this.aliases = const [],
  });

  bool matches(String query) =>
      [en, sr, ...aliases].any((n) => matchesSearch(n, query));

  /// The exercise with exactly this name in either language, if any.
  static CatalogExercise? byName(String name) {
    final key = searchKey(name);
    for (final e in exerciseCatalog) {
      if ([e.en, e.sr, ...e.aliases].any((n) => searchKey(n) == key)) return e;
    }
    return null;
  }
}

const _bw = ExerciseType.bodyweight;
const _time = ExerciseType.time;

const exerciseCatalog = <CatalogExercise>[
  // Chest
  CatalogExercise(
    'bench_press',
    'Bench press',
    'Potisak sa klupe',
    MuscleGroup.chest,
    aliases: ['Benč', 'Benč pres', 'Barbell bench press'],
  ),
  CatalogExercise(
    'incline_bench_press',
    'Incline bench press',
    'Kosi potisak šipkom',
    MuscleGroup.chest,
    aliases: ['Kosi benč'],
  ),
  CatalogExercise(
    'decline_bench_press',
    'Decline bench press',
    'Potisak na negativnoj klupi',
    MuscleGroup.chest,
  ),
  CatalogExercise(
    'dumbbell_bench_press',
    'Dumbbell bench press',
    'Potisak bučicama sa klupe',
    MuscleGroup.chest,
    step: 2,
    aliases: ['Bench bučicama', 'Benč bučicama'],
  ),
  CatalogExercise(
    'incline_dumbbell_press',
    'Incline dumbbell press',
    'Kosi potisak bučicama',
    MuscleGroup.chest,
    step: 2,
    aliases: ['Kosi benč bučicama'],
  ),
  CatalogExercise(
    'machine_chest_press',
    'Machine chest press',
    'Potisak za grudi na mašini',
    MuscleGroup.chest,
    step: 5,
    aliases: ['Chest press'],
  ),
  CatalogExercise(
    'dumbbell_fly',
    'Dumbbell fly',
    'Razvlačenje bučicama',
    MuscleGroup.chest,
    step: 1,
  ),
  CatalogExercise(
    'cable_crossover',
    'Cable crossover',
    'Razvlačenje na sajlama',
    MuscleGroup.chest,
    aliases: ['Cable fly'],
  ),
  CatalogExercise(
    'pec_deck',
    'Pec deck',
    'Peck deck mašina',
    MuscleGroup.chest,
    step: 5,
    aliases: ['Leptir mašina', 'Butterfly'],
  ),
  CatalogExercise(
    'push_up',
    'Push-ups',
    'Sklekovi',
    MuscleGroup.chest,
    type: _bw,
    aliases: ['Push up', 'Pushups', 'Sklek'],
  ),
  CatalogExercise(
    'dips',
    'Dips',
    'Propadanja',
    MuscleGroup.chest,
    type: _bw,
    aliases: ['Dip', 'Propadanje', 'Razboj'],
  ),
  // Back
  CatalogExercise(
    'deadlift',
    'Deadlift',
    'Mrtvo dizanje',
    MuscleGroup.back,
    step: 5,
  ),
  CatalogExercise(
    'pull_up',
    'Pull-ups',
    'Zgibovi',
    MuscleGroup.back,
    type: _bw,
    aliases: ['Pull up', 'Pullups', 'Zgib'],
  ),
  CatalogExercise(
    'chin_up',
    'Chin-ups',
    'Zgibovi pothvatom',
    MuscleGroup.back,
    type: _bw,
    aliases: ['Chin up', 'Chinups'],
  ),
  CatalogExercise(
    'lat_pulldown',
    'Lat pulldown',
    'Povlačenje na lat mašini',
    MuscleGroup.back,
    step: 5,
    aliases: ['Lat mašina'],
  ),
  CatalogExercise(
    'barbell_row',
    'Barbell row',
    'Veslanje šipkom u pretklonu',
    MuscleGroup.back,
    aliases: ['Bent over row', 'Veslanje šipkom'],
  ),
  CatalogExercise(
    'dumbbell_row',
    'Dumbbell row',
    'Veslanje bučicom',
    MuscleGroup.back,
    step: 2,
    aliases: ['One arm row', 'Jednoručno veslanje'],
  ),
  CatalogExercise(
    'cable_row',
    'Seated cable row',
    'Veslanje na sajli sedeći',
    MuscleGroup.back,
    step: 5,
    aliases: ['Cable row', 'Donje veslanje'],
  ),
  CatalogExercise('t_bar_row', 'T-bar row', 'T-veslanje', MuscleGroup.back),
  CatalogExercise(
    'machine_row',
    'Machine row',
    'Veslanje na mašini',
    MuscleGroup.back,
    step: 5,
  ),
  CatalogExercise(
    'inverted_row',
    'Inverted row',
    'Horizontalni zgibovi',
    MuscleGroup.back,
    type: _bw,
    aliases: ['Australian pull ups'],
  ),
  CatalogExercise(
    'straight_arm_pulldown',
    'Straight-arm pulldown',
    'Pulover na sajli',
    MuscleGroup.back,
  ),
  CatalogExercise(
    'back_extension',
    'Back extension',
    'Opružanje leđa na klupi',
    MuscleGroup.back,
    type: _bw,
    aliases: ['Hyperextension', 'Hiperekstenzija'],
  ),
  CatalogExercise(
    'shrug',
    'Shrugs',
    'Sleganje ramenima',
    MuscleGroup.back,
    aliases: ['Shrug', 'Trapez'],
  ),
  // Shoulders
  CatalogExercise(
    'overhead_press',
    'Overhead press',
    'Potisak iznad glave',
    MuscleGroup.shoulders,
    aliases: ['Military press', 'Vojnički potisak', 'Shoulder press'],
  ),
  CatalogExercise(
    'dumbbell_shoulder_press',
    'Dumbbell shoulder press',
    'Potisak bučicama za ramena',
    MuscleGroup.shoulders,
    step: 2,
  ),
  CatalogExercise(
    'arnold_press',
    'Arnold press',
    'Arnold potisak',
    MuscleGroup.shoulders,
    step: 2,
  ),
  CatalogExercise(
    'machine_shoulder_press',
    'Machine shoulder press',
    'Potisak za ramena na mašini',
    MuscleGroup.shoulders,
    step: 5,
  ),
  CatalogExercise(
    'lateral_raise',
    'Lateral raise',
    'Odručenje bučicama',
    MuscleGroup.shoulders,
    step: 1,
    aliases: ['Side raise', 'Bočno podizanje', 'Letenje'],
  ),
  CatalogExercise(
    'cable_lateral_raise',
    'Cable lateral raise',
    'Odručenje na sajli',
    MuscleGroup.shoulders,
    step: 1.25,
  ),
  CatalogExercise(
    'front_raise',
    'Front raise',
    'Predručenje',
    MuscleGroup.shoulders,
    step: 1,
  ),
  CatalogExercise(
    'rear_delt_fly',
    'Rear delt fly',
    'Odručenje u pretklonu',
    MuscleGroup.shoulders,
    step: 1,
    aliases: ['Reverse fly', 'Zadnje rame'],
  ),
  CatalogExercise(
    'face_pull',
    'Face pull',
    'Povlačenje sajle ka licu',
    MuscleGroup.shoulders,
  ),
  CatalogExercise(
    'upright_row',
    'Upright row',
    'Veslanje uz telo',
    MuscleGroup.shoulders,
  ),
  // Biceps
  CatalogExercise(
    'barbell_curl',
    'Barbell curl',
    'Pregib šipkom',
    MuscleGroup.biceps,
    aliases: ['Biceps curl', 'Biceps šipkom'],
  ),
  CatalogExercise(
    'ez_bar_curl',
    'EZ-bar curl',
    'Pregib EZ šipkom',
    MuscleGroup.biceps,
  ),
  CatalogExercise(
    'dumbbell_curl',
    'Dumbbell curl',
    'Pregib bučicama',
    MuscleGroup.biceps,
    step: 1,
    aliases: ['Biceps bučicama'],
  ),
  CatalogExercise(
    'incline_dumbbell_curl',
    'Incline dumbbell curl',
    'Pregib bučicama na kosoj klupi',
    MuscleGroup.biceps,
    step: 1,
  ),
  CatalogExercise(
    'hammer_curl',
    'Hammer curl',
    'Čekić pregib',
    MuscleGroup.biceps,
    step: 1,
    aliases: ['Čekić'],
  ),
  CatalogExercise(
    'preacher_curl',
    'Preacher curl',
    'Skot pregib',
    MuscleGroup.biceps,
    aliases: ['Scott curl', 'Skotova klupa'],
  ),
  CatalogExercise(
    'concentration_curl',
    'Concentration curl',
    'Koncentrisani pregib',
    MuscleGroup.biceps,
    step: 1,
  ),
  CatalogExercise(
    'cable_curl',
    'Cable curl',
    'Pregib na sajli',
    MuscleGroup.biceps,
  ),
  // Triceps
  CatalogExercise(
    'triceps_pushdown',
    'Triceps pushdown',
    'Potisak sajle za triceps',
    MuscleGroup.triceps,
    aliases: ['Pushdown', 'Triceps na sajli'],
  ),
  CatalogExercise(
    'skull_crusher',
    'Skull crushers',
    'Francuski potisak ležeći',
    MuscleGroup.triceps,
    aliases: ['Skullcrusher', 'Lying triceps extension'],
  ),
  CatalogExercise(
    'overhead_triceps_extension',
    'Overhead triceps extension',
    'Francuski potisak iznad glave',
    MuscleGroup.triceps,
    aliases: ['French press'],
  ),
  CatalogExercise(
    'close_grip_bench_press',
    'Close-grip bench press',
    'Potisak sa klupe uskim hvatom',
    MuscleGroup.triceps,
    aliases: ['Uski benč'],
  ),
  CatalogExercise(
    'triceps_kickback',
    'Triceps kickback',
    'Opružanje za triceps u pretklonu',
    MuscleGroup.triceps,
    step: 1,
  ),
  CatalogExercise(
    'bench_dips',
    'Bench dips',
    'Propadanja na klupi',
    MuscleGroup.triceps,
    type: _bw,
  ),
  // Forearms
  CatalogExercise(
    'wrist_curl',
    'Wrist curl',
    'Pregib zgloba',
    MuscleGroup.forearms,
    aliases: ['Podlaktica'],
  ),
  CatalogExercise(
    'reverse_curl',
    'Reverse curl',
    'Pregib nathvatom',
    MuscleGroup.forearms,
  ),
  CatalogExercise(
    'dead_hang',
    'Dead hang',
    'Vis na vratilu',
    MuscleGroup.forearms,
    type: _time,
    aliases: ['Izdržaj u visu'],
  ),
  CatalogExercise(
    'farmers_walk',
    "Farmer's walk",
    'Farmerov hod',
    MuscleGroup.forearms,
    type: _time,
  ),
  // Quads
  CatalogExercise(
    'squat',
    'Squat',
    'Čučanj',
    MuscleGroup.quads,
    aliases: ['Back squat', 'Barbell squat', 'Čučnjevi'],
  ),
  CatalogExercise(
    'front_squat',
    'Front squat',
    'Prednji čučanj',
    MuscleGroup.quads,
  ),
  CatalogExercise(
    'goblet_squat',
    'Goblet squat',
    'Goblet čučanj',
    MuscleGroup.quads,
    step: 2,
  ),
  CatalogExercise(
    'hack_squat',
    'Hack squat',
    'Hak čučanj',
    MuscleGroup.quads,
    step: 5,
  ),
  CatalogExercise(
    'leg_press',
    'Leg press',
    'Nožna presa',
    MuscleGroup.quads,
    step: 10,
    aliases: ['Potisak nogama'],
  ),
  CatalogExercise(
    'leg_extension',
    'Leg extension',
    'Nožna ekstenzija',
    MuscleGroup.quads,
    step: 5,
    aliases: ['Opružanje nogu'],
  ),
  CatalogExercise(
    'lunge',
    'Lunges',
    'Iskoraci',
    MuscleGroup.quads,
    step: 2,
    aliases: ['Lunge', 'Iskorak'],
  ),
  CatalogExercise(
    'bulgarian_split_squat',
    'Bulgarian split squat',
    'Bugarski čučanj',
    MuscleGroup.quads,
    step: 2,
  ),
  CatalogExercise(
    'step_up',
    'Step-ups',
    'Penjanje na klupu',
    MuscleGroup.quads,
    step: 2,
  ),
  CatalogExercise(
    'wall_sit',
    'Wall sit',
    'Izdržaj uz zid',
    MuscleGroup.quads,
    type: _time,
  ),
  // Hamstrings and glutes
  CatalogExercise(
    'romanian_deadlift',
    'Romanian deadlift',
    'Rumunsko mrtvo dizanje',
    MuscleGroup.hamstrings,
    aliases: ['RDL'],
  ),
  CatalogExercise(
    'leg_curl',
    'Leg curl',
    'Nožni pregib',
    MuscleGroup.hamstrings,
    step: 5,
    aliases: ['Zadnja loža', 'Hamstring curl'],
  ),
  CatalogExercise(
    'nordic_curl',
    'Nordic curl',
    'Nordijski pregib',
    MuscleGroup.hamstrings,
    type: _bw,
  ),
  CatalogExercise(
    'good_morning',
    'Good morning',
    'Pretklon sa šipkom',
    MuscleGroup.hamstrings,
  ),
  CatalogExercise(
    'sumo_deadlift',
    'Sumo deadlift',
    'Sumo mrtvo dizanje',
    MuscleGroup.glutes,
    step: 5,
  ),
  CatalogExercise(
    'hip_thrust',
    'Hip thrust',
    'Potisak kukovima',
    MuscleGroup.glutes,
    step: 5,
  ),
  CatalogExercise(
    'glute_bridge',
    'Glute bridge',
    'Most za gluteus',
    MuscleGroup.glutes,
  ),
  CatalogExercise(
    'hip_abduction',
    'Hip abduction',
    'Abdukcija kuka na mašini',
    MuscleGroup.glutes,
    step: 5,
  ),
  CatalogExercise(
    'hip_adduction',
    'Hip adduction',
    'Adukcija kuka na mašini',
    MuscleGroup.quads,
    step: 5,
  ),
  // Calves
  CatalogExercise(
    'standing_calf_raise',
    'Standing calf raise',
    'Podizanje na prste stojeći',
    MuscleGroup.calves,
    step: 5,
    aliases: ['Calf raise', 'Listovi'],
  ),
  CatalogExercise(
    'seated_calf_raise',
    'Seated calf raise',
    'Podizanje na prste sedeći',
    MuscleGroup.calves,
    step: 5,
  ),
  // Core
  CatalogExercise(
    'plank',
    'Plank',
    'Plank',
    MuscleGroup.core,
    type: _time,
    aliases: ['Izdržaj'],
  ),
  CatalogExercise(
    'side_plank',
    'Side plank',
    'Bočni plank',
    MuscleGroup.core,
    type: _time,
  ),
  CatalogExercise(
    'crunch',
    'Crunches',
    'Trbušnjaci',
    MuscleGroup.core,
    type: _bw,
    aliases: ['Crunch', 'Sit ups'],
  ),
  CatalogExercise(
    'cable_crunch',
    'Cable crunch',
    'Trbušnjaci na sajli',
    MuscleGroup.core,
  ),
  CatalogExercise(
    'hanging_leg_raise',
    'Hanging leg raise',
    'Podizanje nogu u visu',
    MuscleGroup.core,
    type: _bw,
    aliases: ['Leg raise'],
  ),
  CatalogExercise(
    'lying_leg_raise',
    'Lying leg raise',
    'Podizanje nogu ležeći',
    MuscleGroup.core,
    type: _bw,
  ),
  CatalogExercise(
    'russian_twist',
    'Russian twist',
    'Ruski tvist',
    MuscleGroup.core,
    type: _bw,
  ),
  CatalogExercise(
    'ab_wheel',
    'Ab wheel rollout',
    'Točkić za trbušnjake',
    MuscleGroup.core,
    type: _bw,
    aliases: ['Ab roller'],
  ),
  // Full body
  CatalogExercise(
    'power_clean',
    'Power clean',
    'Nabačaj',
    MuscleGroup.fullBody,
  ),
  CatalogExercise('snatch', 'Snatch', 'Trzaj', MuscleGroup.fullBody),
  CatalogExercise(
    'push_press',
    'Push press',
    'Potisak sa zamahom nogu',
    MuscleGroup.shoulders,
  ),
  CatalogExercise(
    'thruster',
    'Thruster',
    'Čučanj sa potiskom',
    MuscleGroup.fullBody,
  ),
  CatalogExercise(
    'kettlebell_swing',
    'Kettlebell swing',
    'Zamah girjom',
    MuscleGroup.fullBody,
    step: 4,
    aliases: ['Swing'],
  ),
  CatalogExercise(
    'burpee',
    'Burpees',
    'Marinci',
    MuscleGroup.fullBody,
    type: _bw,
    aliases: ['Burpee', 'Burpi'],
  ),
];
