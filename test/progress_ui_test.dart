import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/models/progress.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/pages/workout_page.dart';
import 'package:trainwise/services/progress_repository.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';

import 'support/fakes.dart';
import 'support/sample.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late ProgressRepository progress;
  setUpAll(initializeDateFormatting);
  setUp(() async {
    db = memoryDatabase();
    progress = ProgressRepository(db, TrainingRepository(db));
    await TrainRepository(db).saveSession(
      const Session(email: 'someone@example.com', spreadsheetId: 's1'),
    );
  });
  tearDown(() => db.close());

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
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> find_(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        120,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axis == Axis.vertical,
            )
            .last,
      );

  testWidgets('weight is logged from Home and can be undone', (tester) async {
    await show(tester);
    await tap(tester, find.text('+ Weight'));
    for (final key in ['8', '2', '.', '4']) {
      await tap(tester, find.text(key).last);
    }
    await tap(tester, find.text('Save'));
    expect((await progress.bodyLog()).single.value, 82.4);
    expect(find.text('82.4 kg'), findsOneWidget);

    await tap(tester, find.text('Body'));
    await find_(tester, find.byTooltip('Delete'));
    await tap(tester, find.byTooltip('Delete'));
    expect(await progress.bodyLog(), isEmpty);
    await tap(tester, find.text('Undo'));
    expect(await progress.bodyLog(), hasLength(1));
  });

  testWidgets('an impossible weight cannot be saved', (tester) async {
    await show(tester);
    await tap(tester, find.text('+ Weight'));
    for (final key in ['8', '2', '4']) {
      await tap(tester, find.text(key).last);
    }
    expect(find.text('Enter a value from 20 to 400.'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await progress.bodyLog(), isEmpty);
  });

  testWidgets('optional measurements, with BMI', (tester) async {
    await progress.saveBody(DateTime.now(), {BodyMetric.weight: 81});
    await show(tester);
    await tap(tester, find.text('Body'));
    await find_(tester, find.byType(Switch));
    await tap(tester, find.byType(Switch));
    await find_(tester, find.text('Add measurements'));
    await tap(tester, find.text('Add measurements'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Body fat'),
      '15,5',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Height'), '180');
    await tap(tester, find.text('Save'));
    final log = await progress.bodyLog();
    expect(
      {for (final r in log) r.metric: r.value},
      {BodyMetric.weight: 81, BodyMetric.bodyFat: 15.5, BodyMetric.height: 180},
    );
    await find_(tester, find.text('BMI, from height and weight'));
    expect(find.text('25'), findsOneWidget);
  });

  testWidgets('goals are added, changed and deleted', (tester) async {
    await fillSample(db);
    await show(tester);
    await tap(tester, find.text('Progress'));
    Future<void> add(String type) async {
      await find_(tester, find.text('New goal'));
      await tap(tester, find.text('New goal'));
      await tap(tester, find.text(type).last);
    }

    await add('Lift');
    await tap(tester, find.text('Save'));
    expect(find.text('Choose an exercise'), findsWidgets);
    await tap(tester, find.text('Choose an exercise'));
    await tap(tester, find.text('Bench press'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg)'),
      '102,5',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Reps'), '5');
    await tap(tester, find.text('Save'));
    expect(find.text('Bench press 102.5 kg × 5'), findsOneWidget);

    await add('Weight');
    await tester.enterText(find.byType(TextFormField), '80');
    await tap(tester, find.text('Save'));
    await add('Weekly');
    await tap(tester, find.text('Save'));
    final goals = {for (final g in await progress.goals()) g.row.type: g};
    expect(goals, hasLength(3));
    expect(goals[GoalType.bodyWeight]!.row.direction, GoalDirection.down);
    expect(goals[GoalType.bodyWeight]!.row.startValue, isNotNull);

    await find_(tester, find.text('Weight 80 kg'));
    await tap(tester, find.text('Weight 80 kg'));
    await tap(tester, find.byTooltip('Delete goal'));
    expect(await progress.goals(), hasLength(2));
    await tap(tester, find.text('Undo'));
    expect(await progress.goals(), hasLength(3));
  });

  testWidgets('Home starts the next routine', (tester) async {
    await fillSample(db);
    await show(tester);
    await tap(tester, find.text('Start'));
    expect(find.byType(WorkoutPage), findsOneWidget);
  });

  for (final language in ['en', 'sr']) {
    testWidgets('every chart fits a small screen ($language)', (tester) async {
      await fillSample(db);
      final bench = (await TrainingRepository(
        db,
      ).exercises()).firstWhere((e) => e.nameEn == 'Bench press');
      await progress.saveGoal(
        progress
            .newGoal(GoalType.strength)
            .copyWith(
              exerciseId: Value(bench.id),
              target: 100,
              targetReps: const Value(5),
              targetDate: const Value('2030-01-01'),
              trainingType: const Value(TrainingType.strength),
            ),
      );
      await show(tester, language: language);
      final sr = language == 'sr';
      Future<void> scrollAll() async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(
            find.byType(ListView).hitTestable().first,
            const Offset(0, -400),
          );
          await tester.pumpAndSettle();
        }
        for (var i = 0; i < 6; i++) {
          await tester.drag(
            find.byType(ListView).hitTestable().first,
            const Offset(0, 400),
          );
          await tester.pumpAndSettle();
        }
      }

      await scrollAll();
      await tap(tester, find.text(sr ? 'Telo' : 'Body'));
      await scrollAll();
      await tap(tester, find.text(sr ? 'Napredak' : 'Progress'));
      await scrollAll();
      await tap(tester, find.text(sr ? 'Grafikoni' : 'Charts'));
      await scrollAll();
      for (final range in ['1M', sr ? 'Sve' : 'All']) {
        await tap(tester, find.text(range));
        await scrollAll();
      }
      // From the overall line to one exercise.
      await tap(
        tester,
        find.text(sr ? 'Pogledaj po vežbama' : 'See each exercise'),
      );
      await tap(tester, find.text(sr ? 'Potisak sa klupe' : 'Bench press'));
      expect(
        find.text(
          sr
              ? 'Procenjeni 1RM, najbolja serija dana'
              : 'Estimated 1RM, best set of the day',
        ),
        findsOneWidget,
      );
      await scrollAll();
    });
  }
}
