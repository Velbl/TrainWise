import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/utils/format.dart';

void main() {
  test('numbers: no needless zeros, comma in Serbian', () {
    expect(formatNumber(80, 'en'), '80');
    expect(formatNumber(82.5, 'en'), '82.5');
    expect(formatNumber(82.5, 'sr'), '82,5');
    expect(formatNumber(1.25, 'en'), '1.25');
    expect(formatNumber(100, 'en', decimals: 0), '100');
    expect(formatWhole(4794, 'en'), '4,794');
    expect(formatWhole(4794, 'sr'), '4.794');
  });

  test('typed numbers take a comma or a dot', () {
    expect(parseNumber('82,5'), 82.5);
    expect(parseNumber(' 82.5 '), 82.5);
    for (final bad in ['', 'x', '1,2,3', 'NaN', 'Infinity']) {
      expect(parseNumber(bad), isNull, reason: bad);
    }
  });

  test('time', () {
    expect(formatSeconds(45), '45 s');
    expect(formatSeconds(90), '1:30');
  });

  test('numpad', () {
    String type(String keys, {bool decimals = true}) => keys
        .split(' ')
        .fold('', (b, k) => applyNumpadKey(b, k, decimals: decimals));
    expect(type('8 2 . 5'), '82.5');
    expect(type('. 5'), '0.5');
    expect(type('0 8'), '8');
    expect(type('1 . 2 5 9'), '1.25');
    expect(type('1 . .'), '1.');
    expect(type('1 2 3 4 5'), '1234');
    expect(type('1 . 2', decimals: false), '12');
    expect(type('1 2 back'), '1');
    expect(type('back'), '');
  });

  group('exercise list', () {
    test('ids and names are unique in both languages', () {
      for (final field in [
        exerciseCatalog.map((e) => e.id),
        exerciseCatalog.map((e) => searchKey(e.en)),
        exerciseCatalog.map((e) => searchKey(e.sr)),
      ]) {
        expect(field.toSet().length, field.length);
      }
    });

    test('search finds both languages, without diacritics', () {
      Iterable<String> find(String q) =>
          exerciseCatalog.where((e) => e.matches(q)).map((e) => e.id);
      expect(find('cucanj'), contains('squat'));
      expect(find('propad'), contains('dips'));
      expect(find('dips'), contains('dips'));
      expect(find('bench inc'), contains('incline_bench_press'));
      expect(find('zzz'), isEmpty);
    });

    test('a typed name is recognised', () {
      expect(CatalogExercise.byName('DIPS')!.sr, 'Propadanja');
      expect(CatalogExercise.byName('propadanja')!.en, 'Dips');
      expect(CatalogExercise.byName('My own lift'), isNull);
    });
  });
}
