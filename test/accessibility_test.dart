import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/food_catalog.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/pages/body_page.dart';
import 'package:trainwise/pages/device_check_page.dart';
import 'package:trainwise/pages/exercise_edit_page.dart';
import 'package:trainwise/pages/exercises_page.dart';
import 'package:trainwise/pages/food_page.dart';
import 'package:trainwise/pages/foods_page.dart';
import 'package:trainwise/pages/goals_page.dart';
import 'package:trainwise/pages/history_page.dart';
import 'package:trainwise/pages/login_page.dart';
import 'package:trainwise/pages/main_navigation.dart';
import 'package:trainwise/pages/routine_edit_page.dart';
import 'package:trainwise/pages/routines_page.dart';
import 'package:trainwise/pages/tour_page.dart';
import 'package:trainwise/pages/workout_page.dart';
import 'package:trainwise/services/food_repository.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';
import 'package:trainwise/utils/app_nav.dart';
import 'package:trainwise/widgets/food_widgets.dart';

import 'support/fakes.dart';
import 'support/sample.dart';

/// Visits every screen, from top to bottom, on a small phone: touch sizes and
/// names for screen readers at normal text size, and that everything fits with
/// text twice as large.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(initializeDateFormatting);

  for (final language in ['en', 'sr']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('every screen, $language, text size $scale', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final semantics = tester.ensureSemantics();

        final problems = <String>{};
        var screen = '';
        final report = FlutterError.onError;
        FlutterError.onError = (details) => problems.add(
          '$screen: ${details.exceptionAsString().split('\n').first} '
          '${RegExp(r'\w+\.dart:\d+').firstMatch(details.toString())?[0]}',
        );

        Future<void> check(String name) async {
          screen = name;
          await tester.pumpAndSettle();
          Future<void> look() async {
            if (scale > 1) return;
            for (final rule in [
              androidTapTargetGuideline,
              labeledTapTargetGuideline,
            ]) {
              final result = await rule.evaluate(tester);
              if (!result.passed) {
                problems.addAll([
                  for (final line in result.reason!.split('\n'))
                    if (line.contains(RegExp('SemanticsNode|Expected')))
                      '$name: $line',
                ]);
              }
            }
          }

          await look();
          final lists = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          for (final list in lists.hitTestable().evaluate().toList()) {
            final position =
                ((list as StatefulElement).state as ScrollableState).position;
            for (var i = 0; i < 30 && position.extentAfter > 0; i++) {
              position.jumpTo(
                min(position.pixels + 300, position.maxScrollExtent),
              );
              await tester.pumpAndSettle();
              await look();
            }
          }
        }

        // A new user, before and after signing in.
        final empty = memoryDatabase();
        var state = appState(empty);
        await state.load();
        await state.setLanguage(language);
        await tester.pumpWidget(TrainWiseApp(state: state));
        await check('sign-in');
        expect(find.byType(LoginPage), findsOneWidget);
        await TrainRepository(empty).saveSession(
          const Session(email: 'someone@example.com', spreadsheetId: 's1'),
        );
        await state.load();
        const tabs = [
          ('Train', AppNav.train, 0),
          ('History', AppNav.train, 1),
          ('Food', AppNav.food, null),
          ('Home', AppNav.home, null),
          ('Body', AppNav.body, null),
          ('Goals', AppNav.progress, 0),
          ('Charts', AppNav.progress, 1),
        ];
        await tester.pumpAndSettle();
        for (final (name, tab, segment) in tabs) {
          AppNav.goTo(tab, segment);
          await check('empty $name');
        }
        final rootNavigator = tester.state<NavigatorState>(
          find.byType(Navigator),
        );
        unawaited(
          rootNavigator.push(
            MaterialPageRoute<void>(builder: (_) => const TourPage()),
          ),
        );
        await check('tour');
        for (var i = 0; i < 4; i++) {
          await tester.tap(find.byType(FilledButton));
          await check('tour ${i + 2}');
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await empty.close();

        // Someone with a few weeks of data.
        final db = memoryDatabase();
        await TrainRepository(db).saveSession(
          const Session(email: 'someone@example.com', spreadsheetId: 's1'),
        );
        await fillSample(db, weeks: 6);
        final training = TrainingRepository(db);
        final progress = ProgressRepository(db, training);
        final food = FoodRepository(db);
        for (final (type, target) in [
          (GoalType.protein, 160.0),
          (GoalType.kcal, 2600.0),
          (GoalType.bodyWeight, 80.0),
          (GoalType.consistency, 3.0),
        ]) {
          await progress.saveGoal(
            progress.newGoal(type).copyWith(target: target),
          );
        }
        final bench = (await training.exercises()).first;
        await progress.saveGoal(
          progress
              .newGoal(GoalType.strength)
              .copyWith(target: 120, exerciseId: Value(bench.id)),
        );
        final now = DateTime.now();
        final ids = <String>[];
        late FoodView egg;
        for (final c in (await loadFoodCatalog()).where(
          (c) => const {
            'Chicken breast, no skin',
            'Egg, boiled',
            'Oats',
          }.contains(c.en),
        )) {
          final f = await food.addFromCatalog(c, 'en');
          ids.add(f.row.id);
          if (c.pieceGrams != null) egg = f;
          for (var d = 0; d < 10; d++) {
            await food.logFood(
              f,
              DateTime(now.year, now.month, now.day - d),
              'en',
            );
          }
        }
        await food.saveMeal(
          name: 'Breakfast',
          items: [for (final id in ids) (id, 50)],
        );
        state = appState(db);
        await state.load();
        await state.setLanguage(language);
        await state.setMacros(true);
        await tester.pumpWidget(TrainWiseApp(state: state));
        await tester.pumpAndSettle();
        for (final (name, tab, segment) in tabs) {
          AppNav.goTo(tab, segment);
          await check(name);
        }

        final context = tester.element(find.byType(MainNavigation));
        final navigator = Navigator.of(context);
        Future<void> back() async {
          navigator.popUntil((r) => r.isFirst);
          await tester.pumpAndSettle();
        }

        Future<void> page(String name, Widget widget) async {
          navigator.push(MaterialPageRoute<void>(builder: (_) => widget));
          await check(name);
          await back();
        }

        // A category chosen, as the chips and the filtered list must fit too.
        Future<void> filtered(String name, Widget widget, int chip) async {
          navigator.push(MaterialPageRoute<void>(builder: (_) => widget));
          await tester.pumpAndSettle();
          final target = find.byType(ChoiceChip).at(chip);
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
          await check(name);
          await back();
        }

        Future<void> opened(String name, void Function() open) async {
          open();
          await check(name);
          await back();
        }

        final routine = (await training.routines()).last;
        final past = (await training.history()).first;
        final meal = (await food.meals()).single;
        await page('add food', FoodsPage(day: now));
        await page('choose food', const FoodsPage());
        await filtered('add food in a category', FoodsPage(day: now), 2);
        await filtered('choose food in a category', const FoodsPage(), 2);
        await page('food', FoodEditPage(food: egg));
        await page(
          'new food',
          FoodEditPage(food: FoodView(food.newFood(''), null)),
        );
        await page('meal', MealEditPage(meal: meal));
        await page('food averages', const FoodTrendPage());
        await page('exercises', const ExercisesPage());
        await filtered('exercises in a category', const ExercisesPage(), 1);
        await page('exercise', ExerciseEditPage(exercise: bench));
        await page('rep ranges', const RepRangesPage());
        await page('device check', const DeviceCheckPage());
        await opened('ready routines', () => chooseTemplate(context));
        for (final type in GoalType.values) {
          await page(
            'goal $type',
            GoalEditPage(type: type, weightNow: 82, taken: const {}),
          );
        }
        await opened(
          'amount',
          () => askAmount(
            context,
            title: egg.name(language),
            units: egg.units,
            usual: (_) => 100,
            nutrition: egg.nutrition,
            macros: true,
            onSave: (_, _) async {},
            onEdit: () {},
          ),
        );
        await opened(
          'quick add',
          () => askNutrition(context, macros: true, onSave: (_, _) async {}),
        );
        await opened('weight', () => logBody(context, BodyMetric.weight));
        await opened('routine', () => openRoutine(context, routine.row.id));
        await opened(
          'past workout',
          () => openPastWorkout(context, past.row.id),
        );
        await tester.tap(find.byIcon(Icons.settings).hitTestable().first);
        await check('settings');
        await back();

        final id = await training.startWorkout(routineId: routine.row.id);
        openWorkout(context, id);
        await check('workout');
        final page_ = find.byType(WorkoutPage);
        await tester.tap(
          find.descendant(of: page_, matching: find.byType(FilledButton)).last,
        );
        await check('workout after a set');
        await tester.tap(
          find.descendant(of: page_, matching: find.byType(OutlinedButton)),
        );
        await check('finish');
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        FlutterError.onError = report;
        semantics.dispose();
        await db.close();
        expect(problems, isEmpty, reason: problems.join('\n'));
      });
    }
  }
}
