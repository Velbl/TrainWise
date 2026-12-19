import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/exercise_catalog.dart';
import 'package:trainwise/models/training.dart';
import 'package:trainwise/pages/workout_page.dart';
import 'package:trainwise/providers/app_state.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';

import 'support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late TrainingRepository repo;
  setUpAll(initializeDateFormatting);
  setUp(() async {
    db = memoryDatabase();
    repo = TrainingRepository(db);
    await TrainRepository(db).saveSession(
      const Session(email: 'someone@example.com', spreadsheetId: 's1'),
    );
  });
  tearDown(() => db.close());

  Future<AppState> show(WidgetTester tester, {FakeGateway? google}) async {
    // A small phone.
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = appState(db, gateway: google);
    await state.load();
    await tester.pumpWidget(TrainWiseApp(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  /// A routine with bench press, done once with 3 x 80 kg x 8.
  Future<String> benchRoutine() async {
    final bench = await repo.addFromCatalog(
      CatalogExercise.byName('Bench press')!,
    );
    final routine = await repo.createRoutine('Push');
    await repo.addRoutineExercise(routine, bench);
    final id = await repo.startWorkout(routineId: routine);
    for (final s in (await repo.workout(id))!.items.single.sets) {
      await repo.updateSet(s.id, const SetValues(kg: 80, reps: 8), done: true);
    }
    await repo.finishWorkout(id);
    return routine;
  }

  Future<List<(double?, int?, bool)>> activeSets() async => [
    for (final i in (await repo.workout(
      (await repo.activeWorkout())!.id,
    ))!.items)
      for (final s in i.sets) (s.kg, s.reps, s.done),
  ];

  testWidgets('a workout from start to finish', (tester) async {
    await benchRoutine();
    await show(tester);
    await tap(tester, find.text('Train'));
    await tap(tester, find.text('Start'));
    expect(find.text('80 × 8'), findsNWidgets(3));

    // Same as last time: one tap.
    await tap(tester, find.text('Log set'));
    expect((await activeSets()).first, (80, 8, true));
    expect(find.textContaining('Set 2 of 3'), findsOneWidget);

    // One step up, also when tapped quickly.
    await tester.tap(find.byTooltip('More kg'));
    await tester.tap(find.byTooltip('More kg'));
    await tester.pump();
    await tester.tap(find.byTooltip('Less reps'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Log set'));
    expect((await activeSets())[1], (85, 7, true));
    expect((await activeSets())[2], (85, 8, false));

    // Typed on the numpad.
    await tap(tester, find.text('85').last);
    for (final key in ['9', '0']) {
      await tap(tester, find.text(key).last);
    }
    await tap(tester, find.text('Log set'));
    expect((await activeSets())[2], (90, 8, true));

    await tap(tester, find.text('Finish workout'));
    expect(find.text('Push done'), findsOneWidget);
    expect(find.textContaining('New record: Bench press'), findsOneWidget);
    await tap(tester, find.text('4'));
    await tester.enterText(find.byType(TextField), 'Felt strong');
    await tap(tester, find.text('Save workout'));
    expect(find.byType(WorkoutPage), findsNothing);
    expect(await repo.activeWorkout(), isNull);
    final last = (await repo.history()).first;
    expect((last.row.feeling, last.row.note), (4, 'Felt strong'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a set without a weight opens the numpad first', (tester) async {
    await show(tester);
    await tap(tester, find.text('Train'));
    await tap(tester, find.text('Empty workout'));
    await tap(tester, find.text('Add exercise'));
    await tester.enterText(find.byType(TextField), 'bench pr');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Bench press'));
    await tap(tester, find.text('Log set'));
    expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
    expect((await activeSets()).any((s) => s.$3), isFalse);
    await tap(tester, find.text('6').last);
    await tap(tester, find.text('0').last);
    await tap(tester, find.text('Log set'));
    expect((await activeSets()).first, (60, 8, true));
  });

  testWidgets('the app reopens in the workout, and every tab can resume it', (
    tester,
  ) async {
    final routine = await benchRoutine();
    await repo.startWorkout(routineId: routine);
    await show(tester);
    expect(find.byType(WorkoutPage), findsOneWidget);
    await tap(tester, find.byIcon(Icons.expand_more));
    expect(find.text('Resume workout'), findsOneWidget);
    await tap(tester, find.text('Body'));
    await tap(tester, find.text('Resume workout'));
    expect(find.byType(WorkoutPage), findsOneWidget);
  });

  testWidgets('a deleted set and a deleted workout come back with undo', (
    tester,
  ) async {
    final routine = await benchRoutine();
    await repo.startWorkout(routineId: routine);
    await show(tester);
    await tap(tester, find.byTooltip('More').last);
    await tap(tester, find.text('Delete set 1'));
    expect(await activeSets(), hasLength(2));
    await tap(tester, find.text('Undo'));
    expect(await activeSets(), hasLength(3));

    await tap(tester, find.text('Finish'));
    expect(find.text('No sets logged yet'), findsOneWidget);
    await tap(tester, find.text('Discard workout'));
    expect(await repo.activeWorkout(), isNull);

    await tap(tester, find.text('Train'));
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Delete workout'));
    expect(await repo.history(), isEmpty);
    await tap(tester, find.text('Undo'));
    expect(await repo.history(), hasLength(1));
  });

  testWidgets('leaving the finish screen keeps the description', (
    tester,
  ) async {
    final routine = await benchRoutine();
    final id = await repo.startWorkout(routineId: routine);
    await show(tester);
    await tap(tester, find.text('Log set'));
    await tap(tester, find.text('Finish'));
    await tester.enterText(find.byType(TextField), 'Tired');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Save workout'), findsNothing);
    expect(find.byType(WorkoutPage), findsOneWidget);
    expect((await repo.workout(id))!.row.note, 'Tired');
  });

  testWidgets('a past workout can be corrected', (tester) async {
    await benchRoutine();
    await show(tester);
    await tap(tester, find.text('Train'));
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Bench press'));
    await tap(tester, find.text('80').first);
    await tap(tester, find.byTooltip('More kg'));
    await tap(tester, find.text('Done').last);
    await tap(tester, find.text('+ Set'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'Done'));
    final entry = (await repo.history()).single;
    expect(entry.sets, 3);
    expect(entry.volume, 82.5 * 8 + 80 * 16);
  });

  testWidgets('a routine is made, and reads in Serbian', (tester) async {
    final state = await show(tester);
    await tap(tester, find.text('Train'));
    await tap(tester, find.text('New routine'));
    await tester.enterText(find.byType(TextField), 'Push');
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Add exercise'));
    await tester.enterText(find.byType(TextField), 'dips');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Dips'));
    expect(find.text('Hypertrophy · 3 × 8–12'), findsOneWidget);
    await state.setLanguage('sr');
    await tester.pumpAndSettle();
    expect(find.text('Propadanja'), findsOneWidget);
    expect(find.text('Hipertrofija · 3 × 8–12'), findsOneWidget);
    await tap(tester, find.text('Propadanja'));
    await tap(tester, find.text('Snaga'));
    await tap(tester, find.text('Sačuvaj'));
    expect(find.text('Snaga · 3 × 3–6'), findsOneWidget);
  });

  testWidgets('an own exercise is created while picking', (tester) async {
    await show(tester);
    await tap(tester, find.text('Train'));
    await tap(tester, find.text('Empty workout'));
    await tap(tester, find.text('Add exercise'));
    await tester.enterText(find.byType(TextField), 'Sled push');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Create "Sled push"'));
    await tap(tester, find.text('Save'));
    expect(find.byType(WorkoutPage), findsOneWidget);
    expect(find.text('Sled push'), findsWidgets);
    expect((await repo.exercises()).single.nameEn, 'Sled push');
  });

  testWidgets('the backup state is shown and an expired sign-in renewed', (
    tester,
  ) async {
    await benchRoutine();
    final google = FakeGateway()..signInExpired = true;
    final state = await show(tester, google: google);
    await tester.runAsync(state.sync.sync);
    await tester.pumpAndSettle();
    await tap(tester, find.byIcon(Icons.cloud_off));
    expect(find.textContaining('sign in again'), findsOneWidget);
    expect(find.textContaining('safe on this device'), findsOneWidget);
  });

  testWidgets('signing in on a new phone restores the data', (tester) async {
    final google = FakeGateway();
    final old = appState(db, gateway: google);
    final sheet = await old.setup.ensureSpreadsheet();
    await benchRoutine();
    await old.sync.start(sheet.spreadsheetId);
    await old.sync.sync();
    expect(old.sync.pending, 0);

    final fresh = memoryDatabase();
    final state = appState(fresh, gateway: google);
    await state.signIn();
    expect(state.problem, isNull, reason: state.problemDetail);
    expect((await state.training.history()).single.sets, 3);
    expect((await state.training.routines()).single.row.name, 'Push');

    // Signing out leaves nothing of the account on the device.
    await state.signOut();
    expect(await state.training.history(), isEmpty);
    expect(await state.training.exercises(), isEmpty);
    await fresh.close();
  });
}
