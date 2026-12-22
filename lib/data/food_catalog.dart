import 'package:flutter/services.dart' show rootBundle;

import '../models/food.dart';
import '../utils/format.dart';

/// What the food list can be narrowed to. Not stored: built-in foods get it
/// from `foods.csv`, everything else is [other].
enum FoodCategory {
  meals,
  meat,
  fish,
  eggsDairy,
  grains,
  vegetables,
  fruit,
  legumesNuts,
  other;

  /// From the `group` column of `foods.csv`.
  static FoodCategory fromGroup(String? group) => switch (group) {
    'meat' => meat,
    'fish' => fish,
    'eggs' || 'dairy' => eggsDairy,
    'grains' => grains,
    'vegetables' => vegetables,
    'fruit' => fruit,
    'legumes' || 'nuts' => legumesNuts,
    _ => other,
  };
}

/// A plain food from the built-in list, per 100 g.
class CatalogFood {
  /// Identifies the food in USDA FoodData Central; stored with the user's food.
  final int fdcId;
  final String en, sr;
  final FoodState state;
  final FoodCategory category;
  final Nutrition per100;
  final double usualGrams;
  final double? pieceGrams;
  const CatalogFood({
    required this.fdcId,
    required this.en,
    required this.sr,
    required this.state,
    this.category = FoodCategory.other,
    required this.per100,
    required this.usualGrams,
    this.pieceGrams,
  });

  String name(String language) => language == 'sr' ? sr : en;

  bool matches(String query) =>
      matchesSearch(en, query) || matchesSearch(sr, query);
}

List<CatalogFood>? _loaded;

/// The built-in list. Part of the app, so it works offline.
Future<List<CatalogFood>> loadFoodCatalog() async => _loaded ??=
    parseFoodCatalog(await rootBundle.loadString('assets/foods.csv'));

List<CatalogFood> parseFoodCatalog(String csv) {
  final lines = csv.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
  final header = parseCsvLine(lines.first);
  return [
    for (final line in lines.skip(1))
      () {
        final row = Map.fromIterables(header, parseCsvLine(line));
        double number(String key) => double.parse(row[key]!);
        return CatalogFood(
          fdcId: int.parse(row['fdc_id']!),
          en: row['name_en']!,
          sr: row['name_sr']!,
          state: switch (row['state']) {
            'raw' => FoodState.raw,
            'cooked' => FoodState.cooked,
            _ => FoodState.ready,
          },
          category: FoodCategory.fromGroup(row['group']),
          per100: Nutrition(
            protein: number('protein_100g'),
            kcal: number('kcal_100g'),
            carbs: number('carbs_100g'),
            fat: number('fat_100g'),
          ),
          usualGrams: number('usual_g'),
          pieceGrams: double.tryParse(row['piece_g']!),
        );
      }(),
  ];
}

/// Fields of one line; quoted fields may hold commas and doubled quotes.
List<String> parseCsvLine(String line) {
  final fields = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == '"') {
      if (quoted && i + 1 < line.length && line[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (c == ',' && !quoted) {
      fields.add(field.toString());
      field.clear();
    } else {
      field.write(c);
    }
  }
  return fields..add(field.toString());
}
