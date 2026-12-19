import 'dart:math';

import 'package:drift/drift.dart';

import '../data/database.dart';
import '../data/food_catalog.dart';
import '../models/food.dart';
import '../models/progress.dart';
import '../utils/format.dart';
import 'synced_store.dart';

/// One of the user's foods.
class FoodView {
  final FoodRow row;

  /// The built-in food it came from.
  final CatalogFood? catalog;
  const FoodView(this.row, this.catalog);

  /// In the chosen language, unless the user gave it another name.
  String name(String language) => _localized(row.name, catalog, language);

  Nutrition get _base => Nutrition(
    protein: row.protein,
    kcal: row.kcal,
    carbs: row.carbs,
    fat: row.fat,
  );

  /// Units this food can be logged in.
  List<FoodUnit> get units => [
    row.unit,
    if (row.unit == FoodUnit.g && row.pieceGrams != null) FoodUnit.piece,
  ];

  Nutrition nutrition(double amount, FoodUnit unit) {
    final own = unit == row.unit ? amount : amount * (row.pieceGrams ?? 0);
    // The sheet can be edited by hand.
    return _base * (row.baseAmount > 0 ? own / row.baseAmount : 0);
  }

  bool matches(String query) =>
      matchesSearch(row.name, query) || (catalog?.matches(query) ?? false);
}

String _localized(String name, CatalogFood? c, String language) =>
    c != null && (name == c.en || name == c.sr) ? c.name(language) : name;

class MealView {
  final MealRow row;

  /// Amounts in the food's own unit.
  final List<(FoodView, double)> items;
  const MealView(this.row, this.items);

  Nutrition get total => items.fold(
    Nutrition.none,
    (sum, i) => sum + i.$1.nutrition(i.$2, i.$1.row.unit),
  );
}

/// A logged entry. Its numbers are its own: changing the food later never
/// changes past days.
class EntryView {
  final FoodLogRow row;
  final FoodView? food;
  const EntryView(this.row, this.food);

  String name(String language) => _localized(row.name, food?.catalog, language);

  Nutrition get nutrition => Nutrition(
    protein: row.protein,
    kcal: row.kcal,
    carbs: row.carbs,
    fat: row.fat,
  );
}

typedef DayTotal = ({DateTime day, Nutrition total});

typedef FoodTargets = ({double? protein, double? kcal});

class FoodDay {
  final List<EntryView> entries;
  final Nutrition total;
  final FoodTargets targets;

  /// Foods and meals, recently and often used first.
  final List<Object> choices;

  /// The last day with entries before this one.
  final DateTime? previous;
  const FoodDay(
    this.entries,
    this.total,
    this.targets,
    this.choices,
    this.previous,
  );
}

/// Foods, meals and what was eaten.
class FoodRepository {
  final SyncedStore _store;
  FoodRepository(TwDatabase db, {DateTime Function()? clock})
    : _store = SyncedStore(db, clock: clock);

  TwDatabase get _db => _store.db;

  /// Order of insertion: SQLite keeps `rowid` when a row changes.
  static final _inserted = OrderingTerm(
    expression: const CustomExpression<int>('rowid'),
  );

  // --- Foods --------------------------------------------------------------

  Future<Map<String, FoodView>> _foods() async {
    final catalog = {for (final c in await loadFoodCatalog()) c.fdcId: c};
    final rows = await (_db.select(
      _db.foods,
    )..where((t) => t.deletedAt.isNull())).get();
    return {for (final r in rows) r.id: FoodView(r, catalog[r.fdcId])};
  }

  Future<List<FoodView>> foods({bool archived = false}) async => [
    for (final f in (await _foods()).values)
      if (f.row.archived == archived) f,
  ];

  /// A blank food for the edit page; stored by [saveFood].
  FoodRow newFood(String name) => FoodRow(
    id: _store.newId(),
    updatedAt: 0,
    name: name,
    baseAmount: 100,
    unit: FoodUnit.g,
    usualAmount: 100,
    protein: 0,
    kcal: 0,
    archived: false,
  );

  Future<void> saveFood(FoodRow row) => _db.transaction(
    () => _store.put(
      _db.foods,
      row.id,
      row.copyWith(updatedAt: _store.stamp(row.updatedAt)),
    ),
  );

  /// The user's copy of a built-in food. An archived one comes back with the
  /// user's own values.
  Future<FoodView> addFromCatalog(CatalogFood c, String language) =>
      _db.transaction(() async {
        final old =
            await (_db.select(_db.foods)
                  ..where((t) => t.fdcId.equals(c.fdcId) & t.deletedAt.isNull())
                  ..limit(1))
                .getSingleOrNull();
        if (old != null && !old.archived) return FoodView(old, c);
        final row =
            old?.copyWith(
              archived: false,
              updatedAt: _store.stamp(old.updatedAt),
            ) ??
            newFood(c.name(language)).copyWith(
              updatedAt: _store.stamp(),
              state: Value(c.state),
              usualAmount: c.usualGrams,
              pieceGrams: Value(c.pieceGrams),
              protein: c.per100.protein,
              kcal: c.per100.kcal,
              carbs: Value(c.per100.carbs),
              fat: Value(c.per100.fat),
              fdcId: Value(c.fdcId),
            );
        await _store.put(_db.foods, row.id, row);
        return FoodView(row, c);
      });

  // --- Meals --------------------------------------------------------------

  Future<List<MealView>> meals() async => _meals(await _foods());

  Future<List<MealView>> _meals(Map<String, FoodView> foods) async {
    final rows = await (_db.select(
      _db.meals,
    )..where((t) => t.deletedAt.isNull())).get();
    final items =
        await (_db.select(_db.mealItems)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(_) => _inserted]))
            .get();
    return [
      for (final m in rows)
        MealView(m, [
          for (final i in items)
            if (i.mealId == m.id)
              if (foods[i.foodId] case final food?) (food, i.amount),
        ]),
    ];
  }

  /// Creates or changes a meal. [items] are food ids with amounts.
  Future<void> saveMeal({
    String? id,
    required String name,
    required List<(String, double)> items,
  }) => _db.transaction(() async {
    final mealId = id ?? _store.newId();
    final old = await (_db.select(
      _db.meals,
    )..where((t) => t.id.equals(mealId))).getSingleOrNull();
    await _store.put(
      _db.meals,
      mealId,
      MealRow(
        id: mealId,
        updatedAt: _store.stamp(old?.updatedAt ?? 0),
        name: name,
      ),
    );
    final before =
        await (_db.select(_db.mealItems)
              ..where((t) => t.mealId.equals(mealId) & t.deletedAt.isNull())
              ..orderBy([(_) => _inserted]))
            .get();
    for (var i = 0; i < max(before.length, items.length); i++) {
      final row = i < before.length ? before[i] : null;
      final stamp = _store.stamp(row?.updatedAt ?? 0);
      final MealItemRow next;
      if (i >= items.length) {
        next = row!.copyWith(updatedAt: stamp, deletedAt: Value(stamp));
      } else {
        final (foodId, amount) = items[i];
        if (row?.foodId == foodId && row?.amount == amount) continue;
        next = MealItemRow(
          id: row?.id ?? _store.newId(),
          updatedAt: stamp,
          mealId: mealId,
          foodId: foodId,
          amount: amount,
        );
      }
      await _store.put(_db.mealItems, next.id, next);
    }
  });

  Future<void> setMealDeleted(String id, {required bool deleted}) =>
      _db.transaction(() async {
        final old = await (_db.select(
          _db.meals,
        )..where((t) => t.id.equals(id))).getSingle();
        final stamp = _store.stamp(old.updatedAt);
        await _store.put(
          _db.meals,
          id,
          old.copyWith(
            updatedAt: stamp,
            deletedAt: Value(deleted ? stamp : null),
          ),
        );
      });

  // --- Log ----------------------------------------------------------------

  /// Logs [amount], or the usual portion. Returns the entry's id, for undo.
  Future<String> logFood(
    FoodView food,
    DateTime day,
    String language, {
    double? amount,
    FoodUnit? unit,
  }) {
    final (a, u) = (amount ?? food.row.usualAmount, unit ?? food.row.unit);
    return _log(
      day,
      food.name(language),
      food.nutrition(a, u),
      foodId: food.row.id,
      amount: a,
      unit: u,
    );
  }

  /// A meal becomes one entry.
  Future<String> logMeal(MealView meal, DateTime day) =>
      _log(day, meal.row.name, meal.total);

  Future<String> quickAdd(DateTime day, String name, Nutrition n) =>
      _log(day, name, n);

  Future<String> _log(
    DateTime day,
    String name,
    Nutrition n, {
    String? foodId,
    double? amount,
    FoodUnit? unit,
  }) async {
    final row = FoodLogRow(
      id: _store.newId(),
      updatedAt: 0,
      date: dayKey(day),
      name: name,
      amount: amount,
      unit: unit,
      protein: n.protein,
      kcal: n.kcal,
      carbs: n.carbs,
      fat: n.fat,
      foodId: foodId,
    );
    await saveEntry(row);
    return row.id;
  }

  Future<void> saveEntry(FoodLogRow row) => _db.transaction(
    () => _store.put(
      _db.foodLog,
      row.id,
      row.copyWith(updatedAt: _store.stamp(row.updatedAt)),
    ),
  );

  /// Changes the amount and keeps the entry's own values per gram.
  Future<void> setAmount(EntryView entry, double amount) {
    final n = entry.nutrition * (amount / entry.row.amount!);
    return saveEntry(
      entry.row.copyWith(
        amount: Value(amount),
        protein: Value(n.protein),
        kcal: Value(n.kcal),
        carbs: Value(n.carbs),
        fat: Value(n.fat),
      ),
    );
  }

  /// Changes an entry without an amount: a quick one or a meal.
  Future<void> changeEntry(EntryView entry, String name, Nutrition n) =>
      saveEntry(
        entry.row.copyWith(
          name: name,
          protein: Value(n.protein),
          kcal: Value(n.kcal),
          carbs: Value(n.carbs),
          fat: Value(n.fat),
        ),
      );

  Future<void> setEntriesDeleted(
    Iterable<String> ids, {
    required bool deleted,
  }) => _db.transaction(() async {
    final rows = await (_db.select(
      _db.foodLog,
    )..where((t) => t.id.isIn(ids))).get();
    for (final old in rows) {
      final stamp = _store.stamp(old.updatedAt);
      await _store.put(
        _db.foodLog,
        old.id,
        old.copyWith(
          updatedAt: stamp,
          deletedAt: Value(deleted ? stamp : null),
        ),
      );
    }
  });

  /// Adds everything logged on [from] to [to]. Returns the new ids, for undo.
  Future<List<String>> copyDay(DateTime from, DateTime to) =>
      _db.transaction(() async {
        final ids = <String>[];
        for (final old in await _entries(from)) {
          final row = old.copyWith(id: _store.newId(), date: dayKey(to));
          await saveEntry(row.copyWith(updatedAt: 0));
          ids.add(row.id);
        }
        return ids;
      });

  /// In the order they were logged.
  Future<List<FoodLogRow>> _entries(DateTime day) =>
      (_db.select(_db.foodLog)
            ..where((t) => t.date.equals(dayKey(day)) & t.deletedAt.isNull())
            ..orderBy([(_) => _inserted]))
          .get();

  static Nutrition _sum(Iterable<FoodLogRow> rows) =>
      rows.fold(Nutrition.none, (sum, r) => sum + EntryView(r, null).nutrition);

  Future<Nutrition> total(DateTime day) async => _sum(await _entries(day));

  /// Daily protein and kcal from the goals.
  Future<FoodTargets> targets() async {
    final rows =
        await (_db.select(_db.goals)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.status.equalsValue(GoalStatus.active) &
                  t.type.isInValues(const [GoalType.protein, GoalType.kcal]),
            ))
            .get();
    double? of(GoalType type) =>
        rows.where((g) => g.type == type).firstOrNull?.target;
    return (protein: of(GoalType.protein), kcal: of(GoalType.kcal));
  }

  Future<FoodDay> day(DateTime day) async {
    final foods = await _foods();
    final rows = await _entries(day);
    final last = _db.foodLog.date.max();
    final previous =
        await (_db.selectOnly(_db.foodLog)
              ..addColumns([last])
              ..where(
                _db.foodLog.deletedAt.isNull() &
                    _db.foodLog.date.isSmallerThanValue(dayKey(day)),
              ))
            .getSingle();
    return FoodDay(
      [for (final r in rows) EntryView(r, foods[r.foodId])],
      _sum(rows),
      await targets(),
      await _choices(foods),
      switch (previous.read(last)) {
        final String key => dayFromKey(key),
        null => null,
      },
    );
  }

  /// Foods and meals to choose from, recently and often used first. A use
  /// counts half as much after two weeks.
  Future<List<Object>> choices() async => _choices(await _foods());

  Future<List<Object>> _choices(Map<String, FoodView> foods) async {
    final today = _store.clock();
    final log = _db.foodLog;
    final uses =
        await (_db.selectOnly(log)
              ..addColumns([log.foodId, log.name, log.date])
              ..where(
                log.deletedAt.isNull() &
                    log.date.isBiggerThanValue(
                      dayKey(DateTime(today.year, today.month, today.day - 90)),
                    ),
              ))
            .get();
    final score = <String, double>{};
    for (final u in uses) {
      final age = daysBetween(dayFromKey(u.read(log.date)!), today);
      // Meals have no food id and are found by name.
      score.update(
        u.read(log.foodId) ?? 'meal:${u.read(log.name)}',
        (s) => s + pow(0.5, age / 14),
        ifAbsent: () => pow(0.5, age / 14).toDouble(),
      );
    }
    final all = <(Object, double, String)>[
      for (final f in foods.values)
        if (!f.row.archived) (f, score[f.row.id] ?? 0, searchKey(f.row.name)),
      for (final m in await _meals(foods))
        if (m.items.isNotEmpty)
          (m, score['meal:${m.row.name}'] ?? 0, searchKey(m.row.name)),
    ];
    all.sort((a, b) {
      final byScore = b.$2.compareTo(a.$2);
      return byScore != 0 ? byScore : a.$3.compareTo(b.$3);
    });
    return [for (final (choice, _, _) in all) choice];
  }

  /// Totals of every logged day, oldest first. Days without entries are
  /// missing, not zero.
  Future<List<DayTotal>> days() async {
    final log = _db.foodLog;
    final protein = log.protein.sum(), kcal = log.kcal.sum();
    final carbs = log.carbs.sum(), fat = log.fat.sum();
    final rows =
        await (_db.selectOnly(log)
              ..addColumns([log.date, protein, kcal, carbs, fat])
              ..where(log.deletedAt.isNull())
              ..groupBy([log.date])
              ..orderBy([OrderingTerm(expression: log.date)]))
            .get();
    return [
      for (final r in rows)
        (
          day: dayFromKey(r.read(log.date)!),
          total: Nutrition(
            protein: r.read(protein),
            kcal: r.read(kcal),
            carbs: r.read(carbs),
            fat: r.read(fat),
          ),
        ),
    ];
  }
}
