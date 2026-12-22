import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/food_catalog.dart';
import 'package:trainwise/models/food.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/services/food_repository.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/sheet_setup_service.dart';
import 'package:trainwise/services/training_repository.dart';

import '../support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final catalog = parseFoodCatalog(File('assets/foods.csv').readAsStringSync());
  CatalogFood builtIn(String en, [FoodState? state]) => catalog.firstWhere(
    (c) => c.en == en && (state == null || c.state == state),
  );

  late TwDatabase db;
  late FoodRepository repo;
  var now = DateTime(2026, 3, 10, 13);
  DateTime day(int d) => DateTime(2026, 3, d);

  setUp(() {
    db = memoryDatabase();
    now = DateTime(2026, 3, 10, 13);
    repo = FoodRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<FoodView> add(String en, [FoodState? state]) =>
      repo.addFromCatalog(builtIn(en, state), 'en');

  test('built-in foods get their category from foods.csv', () {
    expect(builtIn('Egg, boiled').category, FoodCategory.eggsDairy);
    expect(builtIn('Chicken breast, no skin').category, FoodCategory.meat);
    expect(FoodCategory.fromGroup('nuts'), FoodCategory.legumesNuts);
    expect(FoodCategory.fromGroup('legumes'), FoodCategory.legumesNuts);
    expect(FoodCategory.fromGroup('fats'), FoodCategory.other);
    expect(FoodCategory.fromGroup('sweets'), FoodCategory.other);
    expect(FoodCategory.fromGroup(null), FoodCategory.other);
    // Only the built-in "meals" category has no foods in the file.
    final used = catalog.map((c) => c.category).toSet();
    expect(
      used,
      containsAll(FoodCategory.values.toSet()..remove(FoodCategory.meals)),
    );
  });

  test('the built-in list is complete and plausible', () {
    expect(catalog, hasLength(158));
    expect({for (final c in catalog) c.fdcId}, hasLength(catalog.length));
    expect({
      for (final c in catalog) (c.en, c.state),
    }, hasLength(catalog.length));
    for (final c in catalog) {
      expect(c.sr, isNotEmpty);
      expect(c.usualGrams, greaterThan(0), reason: c.en);
      expect(c.per100.isImplausible, isFalse, reason: c.en);
    }
    expect(builtIn('Chicken breast, no skin').sr, 'Pileća prsa bez kože');
    expect(builtIn('Chicken breast, no skin').matches('pileca prsa'), isTrue);
    expect(parseCsvLine('"a, ""b""",,c'), ['a, "b"', '', 'c']);
  });

  test('an entry keeps its numbers when the food changes', () async {
    final rice = await add('White rice', FoodState.raw);
    final id = await repo.logFood(rice, day(10), 'en');
    var entry = (await repo.day(day(10))).entries.single;
    expect((entry.row.amount, entry.row.unit), (75, FoodUnit.g));
    expect(entry.nutrition.kcal, 273.75);

    await repo.saveFood(rice.row.copyWith(kcal: 999));
    entry = (await repo.day(day(10))).entries.single;
    expect(entry.nutrition.kcal, 273.75);
    // Also when its amount is corrected.
    await repo.setAmount(entry, 150);
    entry = (await repo.day(day(10))).entries.single;
    expect((entry.row.id, entry.nutrition.kcal), (id, 547.5));
  });

  test('eggs can be logged in grams or pieces', () async {
    final egg = await add('Egg, boiled');
    expect(egg.units, [FoodUnit.g, FoodUnit.piece]);
    expect(egg.nutrition(3, FoodUnit.piece).protein, 18.9);
    expect(egg.nutrition(150, FoodUnit.g).protein, 18.9);
    expect((await add('White bread')).units, [FoodUnit.g]);
    // A base amount of 0, typed into the sheet.
    final broken = FoodView(egg.row.copyWith(baseAmount: 0), null);
    expect(broken.nutrition(100, FoodUnit.g).kcal, 0);
  });

  test('names follow the language until the user changes them', () async {
    final oats = await add('Oats');
    await repo.logFood(oats, day(10), 'en');
    expect(oats.name('sr'), 'Ovsene pahuljice');
    expect(
      (await repo.day(day(10))).entries.single.name('sr'),
      'Ovsene pahuljice',
    );
    await repo.saveFood(oats.row.copyWith(name: 'My oats'));
    expect((await repo.foods()).single.name('sr'), 'My oats');
  });

  test(
    'a built-in food is added once and comes back from the archive',
    () async {
      final first = await add('Oats');
      expect((await add('Oats')).row.id, first.row.id);
      await repo.saveFood(first.row.copyWith(archived: true, kcal: 400));
      expect(await repo.foods(), isEmpty);
      final back = await add('Oats');
      expect((back.row.id, back.row.kcal), (first.row.id, 400));
      expect(await repo.foods(), hasLength(1));
    },
  );

  test('a meal is one entry and can be changed', () async {
    final oats = await add('Oats'), nuts = await add('Hazelnuts');
    final whey = await add('Whey protein powder (typical)');
    await repo.saveMeal(
      name: 'Breakfast',
      items: [(oats.row.id, 50), (whey.row.id, 33), (nuts.row.id, 20)],
    );
    var meal = (await repo.meals()).single;
    expect(
      [for (final (f, _) in meal.items) f.row.name],
      ['Oats', 'Whey protein powder (typical)', 'Hazelnuts'],
    );
    expect(meal.total.protein, closeTo(6.6 + 25.77 + 3, 0.001));
    await repo.logMeal(meal, day(10));
    final logged = (await repo.day(day(10))).entries.single;
    expect((logged.row.name, logged.row.amount), ('Breakfast', null));
    expect(logged.nutrition.protein, meal.total.protein);

    await repo.saveMeal(
      id: meal.row.id,
      name: 'Oats',
      items: [(oats.row.id, 60), (nuts.row.id, 20)],
    );
    meal = (await repo.meals()).single;
    expect(meal.row.name, 'Oats');
    expect(
      {for (final (f, amount) in meal.items) f.row.id: amount},
      {oats.row.id: 60, nuts.row.id: 20},
    );
    await repo.setMealDeleted(meal.row.id, deleted: true);
    expect(await repo.meals(), isEmpty);
    await repo.setMealDeleted(meal.row.id, deleted: false);
    expect((await repo.meals()).single.items, hasLength(2));
  });

  test('unknown is not zero, and missing days stay missing', () async {
    await repo.quickAdd(day(1), 'Lunch', const Nutrition(kcal: 700));
    await repo.quickAdd(day(3), 'Shake', const Nutrition(protein: 25));
    await repo.quickAdd(
      day(3),
      'Dinner',
      const Nutrition(protein: 40, kcal: 800),
    );
    final days = await repo.days();
    expect([for (final d in days) d.day], [day(1), day(3)]);
    expect([for (final d in days) d.total.protein], [null, 65]);
    expect([for (final d in days) d.total.kcal], [700, 800]);
    expect((await repo.total(day(2))).kcal, isNull);
  });

  test('a day can be copied, and the copy undone', () async {
    final oats = await add('Oats');
    await repo.logFood(oats, day(8), 'en');
    await repo.quickAdd(day(8), 'Lunch', const Nutrition(kcal: 700));
    final today = await repo.day(day(10));
    expect(today.entries, isEmpty);
    expect(today.previous, day(8));
    final ids = await repo.copyDay(day(8), day(10));
    expect(
      [for (final e in (await repo.day(day(10))).entries) e.row.name],
      ['Oats', 'Lunch'],
    );
    expect((await repo.day(day(8))).entries, hasLength(2));
    await repo.setEntriesDeleted(ids, deleted: true);
    expect((await repo.day(day(10))).entries, isEmpty);
    expect((await repo.day(day(8))).entries, hasLength(2));
  });

  test('recent and frequent foods come first', () async {
    final old = await add('Almonds');
    final often = await add('White bread');
    await add('Apple, with skin');
    final recent = await add('Oats');
    for (var i = 0; i < 3; i++) {
      await repo.logFood(old, DateTime(2026, 1, 5 + i), 'en');
      await repo.logFood(often, day(7 + i), 'en');
    }
    await repo.logFood(recent, day(10), 'en');
    expect(
      [for (final c in await repo.choices()) (c as FoodView).row.name],
      ['White bread', 'Oats', 'Almonds', 'Apple, with skin'],
    );
  });

  test('daily targets: protein to reach, kcal to land near', () async {
    final progress = ProgressRepository(
      db,
      TrainingRepository(db),
      clock: () => now,
    );
    await progress.saveGoal(
      progress.newGoal(GoalType.protein).copyWith(target: 160),
    );
    await progress.saveGoal(
      progress.newGoal(GoalType.kcal).copyWith(target: 2600),
    );
    expect(await repo.targets(), (protein: 160.0, kcal: 2600.0));
    Future<GoalView> goal(GoalType type) async =>
        (await progress.goals()).firstWhere((g) => g.row.type == type);

    await repo.quickAdd(day(10), 'x', const Nutrition(protein: 80, kcal: 2300));
    expect((await goal(GoalType.protein)).progress.fraction, 0.5);
    expect((await goal(GoalType.kcal)).progress.reached, isFalse);
    await repo.quickAdd(day(10), 'x', const Nutrition(protein: 90, kcal: 400));
    expect((await goal(GoalType.protein)).progress.reached, isTrue);
    expect((await goal(GoalType.kcal)).progress.reached, isTrue);
    await repo.quickAdd(day(10), 'x', const Nutrition(kcal: 400));
    expect((await goal(GoalType.kcal)).progress.reached, isFalse);

    // The average leaves out today, days without entries and older ones.
    await repo.quickAdd(day(2), 'x', const Nutrition(protein: 10));
    await repo.quickAdd(day(5), 'x', const Nutrition(protein: 100));
    await repo.quickAdd(day(9), 'x', const Nutrition(protein: 140));
    final protein = await goal(GoalType.protein);
    expect((protein.average, protein.loggedDays), (120, 2));
  });

  test('foods, meals and the log are backed up and restored', () async {
    final google = FakeGateway();
    final sheet = (await SheetSetupService(
      google,
    ).ensureSpreadsheet()).spreadsheetId;
    final sync = syncService(db, google);
    await sync.start(sheet);
    final oats = await add('Oats'), egg = await add('Egg, boiled');
    await repo.saveFood(repo.newFood('Skyr').copyWith(protein: 11, kcal: 63));
    await repo.saveMeal(
      name: 'Breakfast',
      items: [(oats.row.id, 50), (egg.row.id, 100)],
    );
    await repo.logFood(egg, day(10), 'en', amount: 2, unit: FoodUnit.piece);
    await repo.quickAdd(day(10), 'Lunch', const Nutrition(kcal: 700));
    await sync.sync();
    expect(sync.problem, isNull, reason: sync.problemDetail);
    expect(
      {for (final r in google.rows('MealItems_Table')) (r['meal'], r['food'])},
      {('Breakfast', 'Oats'), ('Breakfast', 'Egg, boiled')},
    );
    final lunch = google
        .rows('FoodLog_Table')
        .firstWhere((r) => r['name'] == 'Lunch');
    expect((lunch['kcal'], lunch['protein']), (700, ''));

    final other = memoryDatabase();
    final restore = syncService(other, google);
    await restore.restore(sheet, () async {});
    Object json(List<dynamic> rows) => unorderedEquals([
      for (final r in rows) (r as dynamic).toJson() as Object,
    ]);
    List<Object> plain(List<dynamic> rows) => [
      for (final r in rows) (r as dynamic).toJson() as Object,
    ];
    for (final (a, b) in [
      (await other.select(other.foods).get(), await db.select(db.foods).get()),
      (await other.select(other.meals).get(), await db.select(db.meals).get()),
      (
        await other.select(other.mealItems).get(),
        await db.select(db.mealItems).get(),
      ),
      (
        await other.select(other.foodLog).get(),
        await db.select(db.foodLog).get(),
      ),
    ]) {
      expect(a, isNotEmpty);
      expect(plain(a), json(b));
    }
    restore.dispose();
    sync.dispose();
    await other.close();
  });

  test('a phase 3 database gets the new tables and keeps its data', () async {
    final schema = [
      for (final r
          in await db
              .customSelect(
                "SELECT name, sql FROM sqlite_master WHERE sql IS NOT NULL "
                "AND name NOT LIKE 'sqlite_%'",
              )
              .get())
        (r.read<String>('name'), r.read<String>('sql')),
    ];
    const added = [
      'foods',
      'meals',
      'meal_items',
      'meal_items_meal',
      'food_log',
      'food_log_date',
    ];
    final old = TwDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final (name, sql) in schema) {
            if (!added.contains(name)) raw.execute(sql);
          }
          raw
            ..execute(
              "INSERT INTO body_log (id, updated_at, date, metric, value) "
              "VALUES ('b1', 1, '2026-03-01', 'weight', 82.5)",
            )
            ..execute('PRAGMA user_version = 3');
        },
      ),
    );
    final progress = ProgressRepository(old, TrainingRepository(old));
    expect((await progress.bodyLog()).single.value, 82.5);
    final food = FoodRepository(old);
    await food.logFood(
      await food.addFromCatalog(builtIn('Oats'), 'en'),
      day(10),
      'en',
    );
    expect((await food.day(day(10))).entries, hasLength(1));
    final names = {
      for (final r
          in await old.customSelect('SELECT name FROM sqlite_master').get())
        r.read<String>('name'),
    };
    expect(names, containsAll(added));
    await old.close();
  });

  test('carbs and fat survive a change of the food', () async {
    final oats = await add('Oats');
    await repo.saveFood(oats.row.copyWith(fat: const Value(7)));
    final food = (await repo.foods()).single;
    expect((food.row.carbs, food.row.fat), (67.7, 7));
  });
}
