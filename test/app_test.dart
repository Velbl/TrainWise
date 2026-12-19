import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trainwise/app.dart';
import 'package:trainwise/data/database.dart';
import 'package:trainwise/pages/login_page.dart';
import 'package:trainwise/pages/main_navigation.dart';
import 'package:trainwise/providers/app_state.dart';
import 'package:trainwise/services/train_repository.dart';
import 'package:trainwise/utils/app_nav.dart';

import 'support/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late TwDatabase db;
  setUpAll(initializeDateFormatting);
  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  const session = Session(email: 'a@example.com', spreadsheetId: 's1');

  Future<void> show(WidgetTester tester, AppState state) async {
    // A small phone.
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await state.load();
    await tester.pumpWidget(TrainWiseApp(state: state));
    await tester.pumpAndSettle();
  }

  testWidgets('with a saved session the app opens without calling Google', (
    tester,
  ) async {
    await TrainRepository(db).saveSession(session);
    final google = FakeGateway();
    var signIns = 0;
    await show(
      tester,
      appState(
        db,
        gateway: google,
        signIn: () async {
          signIns++;
          throw Exception('offline');
        },
      ),
    );
    expect(find.byType(MainNavigation), findsOneWidget);
    expect(signIns, 0);
    expect(google.calls, isEmpty);
  });

  testWidgets('first sign-in creates the sheet and opens Home', (tester) async {
    final google = FakeGateway();
    await show(tester, appState(db, gateway: google));
    expect(find.byType(LoginPage), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigation), findsOneWidget);
    expect((await TrainRepository(db).session())!.spreadsheetId, 'sheet1');
  });

  testWidgets('a failed sheet search stays on sign-in and can be retried', (
    tester,
  ) async {
    final google = FakeGateway()..failing.add('find');
    await show(tester, appState(db, gateway: google));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nothing was created'), findsOneWidget);
    expect(await TrainRepository(db).session(), isNull);

    google.failing.clear();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigation), findsOneWidget);
    expect(google.files, hasLength(1));
  });

  testWidgets('closing the Google window is explained', (tester) async {
    await show(tester, appState(db, signIn: () async => null));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.textContaining('closed before'), findsOneWidget);
  });

  test('a second tap during sign-in does nothing', () async {
    final answer = Completer<String?>();
    var signIns = 0;
    final state = appState(
      db,
      signIn: () {
        signIns++;
        return answer.future;
      },
    );
    final first = state.signIn();
    await state.signIn();
    answer.complete(null);
    await first;
    expect(signIns, 1);
  });

  testWidgets('changing the language changes the screen and is kept', (
    tester,
  ) async {
    await TrainRepository(db).saveSession(session);
    final state = appState(db);
    await show(tester, state);
    expect(find.text('Food'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Srpski'));
    await tester.pumpAndSettle();
    expect(find.text('Hrana'), findsOneWidget);
    expect(await TrainRepository(db).language(), 'sr');
  });

  test('the phone language is used until one is chosen', () async {
    expect(appState(db, deviceLanguage: 'sr').language, 'sr');
    expect(appState(db, deviceLanguage: 'de').language, 'en');
  });

  testWidgets('tabs and segments switch, also through AppNav', (tester) async {
    await TrainRepository(db).saveSession(session);
    await show(tester, appState(db));
    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    expect(find.textContaining('active workout').hitTestable(), findsOneWidget);
    expect(AppNav.goTo(AppNav.progress, 1), isTrue);
    await tester.pumpAndSettle();
    expect(find.textContaining('strength trend').hitTestable(), findsOneWidget);
  });

  testWidgets('device check saves and counts records', (tester) async {
    await show(tester, appState(db));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device check'));
    await tester.pumpAndSettle();
    expect(find.text('Saved test records: 0'), findsOneWidget);
    await tester.tap(find.text('Save a test record'));
    await tester.pumpAndSettle();
    expect(find.text('Saved test records: 1'), findsOneWidget);
  });

  testWidgets('signing out works even when Google cannot be reached', (
    tester,
  ) async {
    await TrainRepository(db).saveSession(session);
    await show(
      tester,
      appState(db, signOut: () async => throw Exception('offline')),
    );
    await tester.tap(find.byIcon(Icons.settings).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(await TrainRepository(db).session(), isNull);
  });

  testWidgets('without lasting storage the app refuses to be used', (
    tester,
  ) async {
    await TrainRepository(db).saveSession(session);
    await show(tester, appState(db, persistent: false));
    expect(find.byType(MainNavigation), findsNothing);
    expect(find.textContaining("can't save data"), findsOneWidget);
  });
}
