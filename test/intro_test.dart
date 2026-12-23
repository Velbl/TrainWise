import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/data/routine_templates.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/services/training_repository.dart';
import 'package:trainwise/theme/tw_theme.dart';
import 'package:trainwise/pages/tour_page.dart';
import 'package:trainwise/widgets/get_started_card.dart';

import 'support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  late TrainingRepository training;
  setUpAll(initializeDateFormatting);
  setUp(() async {
    db = memoryDatabase();
    training = TrainingRepository(db);
    await TrainRepository(db).saveSession(
      const Session(email: 'someone@example.com', spreadsheetId: 's1'),
    );
  });
  tearDown(() => db.close());

  Future<void> show(WidgetTester tester, {String language = 'en'}) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = appState(db);
    await state.load();
    await state.setLanguage(language);
    await tester.pumpWidget(TrainWiseApp(key: UniqueKey(), state: state));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  testWidgets('first steps lead to a routine, a target and a weight', (
    tester,
  ) async {
    await show(tester);
    expect(find.byType(GetStartedCard), findsOneWidget);

    await tap(tester, find.text('Plan your first routine'));
    await tap(tester, find.text('Full body A'));
    final routine = (await training.routines()).single;
    expect(routine.row.name, 'Full body A');
    expect([
      for (final i in routine.items) i.exercise.catalogId,
    ], routineTemplates.first.exercises);
    // It opens, to be changed at once.
    expect(find.text('Squat'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Home'));

    await tap(tester, find.text('Set a protein or kcal target'));
    await tester.enterText(find.byType(TextFormField), '160');
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Add your first weight'));
    for (final key in ['8', '2']) {
      await tap(tester, find.text(key).last);
    }
    await tap(tester, find.text('Save'));
    expect(find.byType(GetStartedCard), findsNothing);
    expect(find.textContaining('Full body A'), findsOneWidget);
  });

  testWidgets('closed first steps stay closed until signing out', (
    tester,
  ) async {
    await show(tester);
    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(GetStartedCard), findsNothing);
    await show(tester);
    expect(find.byType(GetStartedCard), findsNothing);
    // Without the card, the way to a first routine is still there.
    expect(find.text('Plan your first routine'), findsOneWidget);
    await TrainRepository(db).clearAccountData();
    expect(await TrainRepository(db).introClosed(), isFalse);
  });

  testWidgets('the tour opens once on first start and can be shown again', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = appState(db, tour: true);
    await state.load();
    await tester.pumpWidget(TrainWiseApp(key: UniqueKey(), state: state));
    await tester.pumpAndSettle();
    expect(find.byType(TourPage), findsOneWidget);
    expect(find.text('Train fast'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('Next'));
    }
    expect(find.text('Progress and backup'), findsOneWidget);
    await tap(tester, find.text('Get started'));
    expect(find.byType(TourPage), findsNothing);
    expect(await TrainRepository(db).tourSeen(), isTrue);

    // Not again at the next start, but from the settings menu.
    final again = appState(db, tour: true);
    await again.load();
    await tester.pumpWidget(TrainWiseApp(key: UniqueKey(), state: again));
    await tester.pumpAndSettle();
    expect(find.byType(TourPage), findsNothing);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Show intro'));
    expect(find.byType(TourPage), findsOneWidget);
    await tap(tester, find.text('Skip'));
    expect(find.byType(TourPage), findsNothing);
  });

  test('ready routines use known exercises and keep existing ones', () async {
    for (final template in routineTemplates) {
      expect(template.items, hasLength(template.exercises.length));
      await training.createFromTemplate(template, 'sr');
    }
    final routines = await training.routines();
    expect(
      [for (final r in routines) r.row.name],
      ['Celo telo A', 'Celo telo B', 'Guranje', 'Povlačenje', 'Noge'],
    );
    // An exercise used in several routines exists once.
    final ids = {for (final t in routineTemplates) ...t.exercises};
    expect(await training.exercises(), hasLength(ids.length));
  });

  test('text colors are readable on their backgrounds', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
      return max(x, y) / min(x, y);
    }

    Color tint(Color c, double alpha, Color on) =>
        Color.alphaBlend(c.withValues(alpha: alpha), on);
    const surfaces = [TwColors.bg, TwColors.surface, TwColors.surfaceHigh];
    for (final (text, background) in [
      for (final s in surfaces) ...[
        (TwColors.text, s),
        (TwColors.textMuted, s),
        (TwColors.accent, s),
        (TwColors.warning, s),
        (TwColors.negative, s),
        (TwColors.positive, s),
      ],
      (TwColors.bg, TwColors.accent),
      // Selected choices lie on the page or on a card.
      for (final s in [TwColors.bg, TwColors.surface]) ...[
        (TwColors.accent, tint(TwColors.accent, 0.2, s)),
        (TwColors.strengthText, tint(TwColors.strength, 0.2, s)),
      ],
    ]) {
      expect(
        contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '$text on $background',
      );
    }
    // Marks and icons need 3:1.
    for (final mark in [TwColors.body, TwColors.food, ...TwColors.typeShades]) {
      expect(
        contrast(mark, TwColors.surface),
        greaterThanOrEqualTo(3),
        reason: '$mark',
      );
    }
  });
}
