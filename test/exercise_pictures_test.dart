import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/data/exercise_pictures.dart';

void main() {
  final credits = File('docs/picture-credits.md').readAsStringSync();

  test('every picture belongs to a built-in exercise and has its file', () {
    final ids = exerciseCatalog.map((c) => c.id).toSet();
    for (final entry in exercisePictures.entries) {
      expect(ids, contains(entry.key));
      expect(File(entry.value.asset).existsSync(), isTrue, reason: entry.key);
    }
  });

  test('every picture has an author, a license and a line in the credits', () {
    for (final entry in exercisePictures.entries) {
      final p = entry.value;
      expect(p.author, isNotEmpty, reason: entry.key);
      expect(p.license, startsWith('CC BY-SA'), reason: entry.key);
      expect(credits, contains('| ${entry.key} | ${p.author} |'));
    }
  });

  test('no file in assets/exercises is left without a credit', () {
    for (final f in Directory('assets/exercises').listSync()) {
      final id = f.uri.pathSegments.last.replaceAll('.webp', '');
      expect(exercisePictures, contains(id));
    }
  });

  test('pictures stay small', () {
    final bytes = Directory('assets/exercises')
        .listSync()
        .whereType<File>()
        .fold<int>(0, (sum, f) => sum + f.lengthSync());
    expect(bytes, lessThan(1024 * 1024));
  });

  test('an exercise without a picture has none', () {
    expect(ExercisePicture.of(null), isNull);
    expect(ExercisePicture.of('no_such_exercise'), isNull);
  });
}
