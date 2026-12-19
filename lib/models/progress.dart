/// What is measured on the body. The names are stored; never change one.
enum BodyMetric {
  weight,
  bodyFat,
  fatMass,
  muscle,
  water,
  metabolism,
  waist,
  chest,
  arm,
  thigh,

  /// Only used to calculate BMI.
  height;

  /// Offered next to weight when the user turns on more measurements.
  static const extras = [
    bodyFat,
    fatMass,
    muscle,
    water,
    metabolism,
    waist,
    chest,
    arm,
    thigh,
    height,
  ];

  String get unit => switch (this) {
    weight || fatMass || muscle => 'kg',
    bodyFat || water => '%',
    metabolism => 'kcal',
    waist || chest || arm || thigh || height => 'cm',
  };

  /// Values outside are surely typing mistakes.
  (double, double) get limits => switch (this) {
    weight => (20, 400),
    fatMass || muscle => (1, 300),
    bodyFat || water => (1, 90),
    metabolism => (300, 8000),
    waist || chest => (30, 300),
    arm || thigh => (10, 150),
    height => (100, 250),
  };
}

enum GoalType {
  strength,
  bodyWeight,
  consistency,
  protein,
  kcal;

  /// Daily targets, shown as rings.
  bool get isFood => this == protein || this == kcal;
}

enum GoalDirection { up, down, near }

enum GoalStatus { active, archived }

/// A calendar date as stored: "2026-03-09", the same in every time zone.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dayFromKey(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Whole calendar days from [a] to [b], unaffected by daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// The Monday of [d]'s week.
DateTime weekOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));
