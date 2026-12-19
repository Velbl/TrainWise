/// How an amount is measured. The names are stored; never change one.
enum FoodUnit { g, ml, piece }

/// The same food differs a lot raw and cooked, so this is always shown.
enum FoodState { raw, cooked, ready }

/// Protein, kcal, carbs and fat. Null means not known, which isn't zero: a
/// quick entry of only kcal must not pull down the protein average.
class Nutrition {
  final double? protein, kcal, carbs, fat;
  const Nutrition({this.protein, this.kcal, this.carbs, this.fat});

  static const none = Nutrition();

  Nutrition operator *(double factor) => Nutrition(
    protein: _round(protein, factor),
    kcal: _round(kcal, factor),
    carbs: _round(carbs, factor),
    fat: _round(fat, factor),
  );

  Nutrition operator +(Nutrition other) => Nutrition(
    protein: _add(protein, other.protein),
    kcal: _add(kcal, other.kcal),
    carbs: _add(carbs, other.carbs),
    fat: _add(fat, other.fat),
  );

  static double? _add(double? a, double? b) =>
      a == null ? b : (b == null ? a : a + b);

  /// Two decimals, so the sheet stays readable.
  static double? _round(double? v, double factor) =>
      v == null ? null : (v * factor * 100).roundToDouble() / 100;

  /// Protein has 4 kcal per gram, so it can't be clearly more than all kcal.
  bool get isImplausible =>
      protein != null && kcal != null && protein! * 4 > kcal! * 1.1 + 5;
}

/// More protein than this in a day is surely a typing mistake.
const maxDailyProtein = 500.0;

/// Near a kcal target means within 10%, over or under.
bool isNearKcal(double kcal, double target) =>
    (kcal - target).abs() <= target * 0.1;
