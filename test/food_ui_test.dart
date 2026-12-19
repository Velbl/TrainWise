import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/food_catalog.dart';
import 'package:trainwise/models/food.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/services/food_repository.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';

import 'support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late FoodRepository food;
  setUpAll(initializeDateFormatting);
  setUp(() async {
    db = memoryDatabase();
    food = FoodRepository(db);
    await TrainRepository(db).saveSession(
      const Session(email: 'someone@example.com', spreadsheetId: 's1'),
    );
  });
  tearDown(() => db.close());

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago(int days) => DateTime(now.year, now.month, now.day - days);

  Future<FoodView> add(String en) async => food.addFromCatalog(
    (await loadFoodCatalog()).firstWhere((c) => c.en == en),
    'en',
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, {String language = 'en'}) async {
    // A small phone.
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = appState(db);
    await state.load();
    await state.setLanguage(language);
    await tester.pumpWidget(TrainWiseApp(state: state));
    await tester.pumpAndSettle();
    await tap(tester, find.text(language == 'sr' ? 'Hrana' : 'Food'));
  }

  Future<List<EntryView>> entries([DateTime? day]) async =>
      (await food.day(day ?? today)).entries;

  testWidgets('a saved food is logged with one tap, and undone', (
    tester,
  ) async {
    await add('Oats');
    await show(tester);
    await tap(tester, find.text('Oats'));
    expect((await entries()).single.row.foodId, isNotNull);
    await tap(tester, find.text('Undo'));
    expect(await entries(), isEmpty);
  });

  testWidgets('holding a food asks for another amount, also in pieces', (
    tester,
  ) async {
    await add('Egg, boiled');
    await show(tester);
    await tester.ensureVisible(find.text('Egg, boiled'));
    await tester.longPress(find.text('Egg, boiled'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Pieces'));
    await tap(tester, find.text('3').last);
    await tap(tester, find.text('Save'));
    final row = (await entries()).single.row;
    expect((row.amount, row.unit, row.protein), (3, FoodUnit.piece, 18.9));
  });

  testWidgets('a built-in food is found in either language and logged', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, find.text('Add food'));
    await tester.enterText(find.byType(TextField), 'pileca prsa');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Chicken breast, no skin'));
    expect(await entries(), hasLength(1));
    expect(await food.foods(), hasLength(1));
    // Back on the day, with the entry.
    expect(find.text('Quick add'), findsOneWidget);
  });

  testWidgets('quick add needs a number and warns about typing mistakes', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, find.text('Quick add'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter protein, kcal or both.'), findsOneWidget);
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Protein'), '200');
    await tester.enterText(field('Kcal'), '300');
    await tester.pumpAndSettle();
    expect(find.textContaining('Check the numbers'), findsOneWidget);
    // Only a warning: it can still be saved.
    await tap(tester, find.text('Save'));
    final row = (await entries()).single.row;
    expect((row.protein, row.kcal, row.name), (200, 300, 'Quick add'));
  });

  testWidgets('an own food is created and then offered', (tester) async {
    await show(tester);
    await tap(tester, find.text('Add food'));
    await tap(tester, find.text('New food'));
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Name'), 'Skyr');
    await tester.enterText(field('Protein'), '11');
    await tester.enterText(field('Kcal'), '63,5');
    await tap(tester, find.text('Save'));
    expect((await food.foods()).single.row.kcal, 63.5);
    await tap(tester, find.text('Skyr'));
    expect((await entries()).single.row.kcal, 63.5);
  });

  testWidgets('a meal is made from foods and logged as one entry', (
    tester,
  ) async {
    await add('Oats');
    await show(tester);
    await tap(tester, find.text('Add food'));
    await tap(tester, find.text('New meal'));
    await tester.enterText(find.byType(TextField), 'Breakfast');
    await tap(tester, find.text('Add food'));
    await tap(tester, find.textContaining('Oats'));
    await tap(tester, find.text('Save').last);
    await tap(tester, find.text('Save'));
    expect((await food.meals()).single.items, hasLength(1));
    await tap(tester, find.text('Breakfast'));
    expect((await entries()).single.row.name, 'Breakfast');
  });

  testWidgets('another day is shown and copied', (tester) async {
    await food.quickAdd(ago(1), 'Lunch', const Nutrition(kcal: 700));
    await show(tester);
    expect(find.text('Nothing logged for this day'), findsOneWidget);
    await tap(tester, find.textContaining('Copy from'));
    expect((await entries()).single.row.name, 'Lunch');
    await tap(tester, find.text('Undo'));
    expect(await entries(), isEmpty);
    await tap(tester, find.byTooltip('Previous day'));
    expect(find.text('Lunch'), findsOneWidget);
    await tap(tester, find.byTooltip('Delete'));
    expect(await entries(ago(1)), isEmpty);
  });

  testWidgets('a target is set from its ring', (tester) async {
    await food.quickAdd(today, 'Lunch', const Nutrition(protein: 80));
    await show(tester);
    await tap(tester, find.text('Set target'));
    await tester.enterText(find.byType(TextFormField), '160');
    await tap(tester, find.text('Save'));
    expect((await food.targets()).protein, 160);
    expect(find.text('of 160 g'), findsOneWidget);
    await tap(tester, find.text('Home'));
    expect(find.text('of 160 g'), findsOneWidget);
  });

  testWidgets('averages say how many days were logged', (tester) async {
    await food.quickAdd(ago(1), 'x', const Nutrition(protein: 100));
    await food.quickAdd(ago(3), 'x', const Nutrition(protein: 140, kcal: 9));
    await food.quickAdd(today, 'x', const Nutrition(protein: 1));
    await show(tester);
    await tap(tester, find.text('Protein and kcal over time'));
    expect(find.text('120 g'), findsOneWidget);
    expect(find.textContaining('average of logged days (2 of'), findsOneWidget);
    await tap(tester, find.byTooltip('Goals'));
    expect(find.text('New goal'), findsOneWidget);
  });

  testWidgets('everything fits in Serbian on a small phone', (tester) async {
    final progress = ProgressRepository(db, TrainingRepository(db));
    for (final (type, target) in [
      (GoalType.protein, 160.0),
      (GoalType.kcal, 2600.0),
    ]) {
      await progress.saveGoal(progress.newGoal(type).copyWith(target: target));
    }
    for (final en in ['Oats', 'Egg, boiled', 'Chicken breast, no skin']) {
      final f = await add(en);
      for (var d = 0; d < 20; d++) {
        await food.logFood(f, ago(d), 'en');
      }
    }
    await show(tester, language: 'sr');
    expect(find.text('Ovsene pahuljice'), findsWidgets);
    final link = find.text('Proteini i kcal kroz vreme');
    await tester.scrollUntilVisible(
      link,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, link);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dodaj hranu'),
      -150,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Dodaj hranu'));
    await tap(tester, find.text('Nova hrana'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Novi obrok'));
    expect(tester.takeException(), isNull);
  });
}
