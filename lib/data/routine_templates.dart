import 'exercise_catalog.dart';

/// A ready routine to start from. It becomes the user's own and can be
/// changed like any other.
class RoutineTemplate {
  final String en, sr;

  /// Ids in [exerciseCatalog], in order.
  final List<String> exercises;
  const RoutineTemplate(this.en, this.sr, this.exercises);

  String name(String language) => language == 'sr' ? sr : en;

  List<CatalogExercise> get items => [
    for (final id in exercises) exerciseCatalog.firstWhere((e) => e.id == id),
  ];
}

const routineTemplates = [
  RoutineTemplate('Full body A', 'Celo telo A', [
    'squat',
    'bench_press',
    'barbell_row',
    'lateral_raise',
    'plank',
  ]),
  RoutineTemplate('Full body B', 'Celo telo B', [
    'romanian_deadlift',
    'overhead_press',
    'lat_pulldown',
    'leg_press',
    'hanging_leg_raise',
  ]),
  RoutineTemplate('Push', 'Guranje', [
    'bench_press',
    'overhead_press',
    'incline_dumbbell_press',
    'lateral_raise',
    'triceps_pushdown',
  ]),
  RoutineTemplate('Pull', 'Povlačenje', [
    'pull_up',
    'barbell_row',
    'cable_row',
    'face_pull',
    'barbell_curl',
  ]),
  RoutineTemplate('Legs', 'Noge', [
    'squat',
    'romanian_deadlift',
    'leg_press',
    'leg_curl',
    'standing_calf_raise',
  ]),
];
