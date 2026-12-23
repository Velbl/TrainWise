import 'package:flutter/widgets.dart';

import '../data/open_database.dart';
import '../services/food_repository.dart';
import '../services/progress_repository.dart';
import '../services/sheet_setup_service.dart';
import '../services/sync_service.dart';
import '../services/train_repository.dart';
import '../services/training_repository.dart';

enum SignInStep { idle, signingIn, preparingSheet, restoring }

enum SignInProblem { cancelled, signInFailed, sheetFailed, sheetIncompatible }

/// Language, session and sign-in for the whole app.
class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.storage,
    required this.signInWithGoogle,
    required this.signOutOfGoogle,
    required this.setup,
    required this.training,
    required this.progress,
    required this.food,
    required this.sync,
    required String deviceLanguage,
    this.tourOnFirstOpen = true,
  }) : _language = languages.containsKey(deviceLanguage)
           ? deviceLanguage
           : 'en';

  final TrainRepository repository;
  final StorageInfo storage;
  final SheetSetupService setup;
  final TrainingRepository training;
  final ProgressRepository progress;
  final FoodRepository food;
  final SyncService sync;

  /// Tests switch the tour off, so they open straight on Home.
  final bool tourOnFirstOpen;

  /// Returns the account's email, or null when the user closed the window.
  final Future<String?> Function() signInWithGoogle;
  final Future<void> Function() signOutOfGoogle;

  /// Language code and its own name, as shown in settings.
  static const languages = {'en': 'English', 'sr': 'Srpski'};

  static const supportedLocales = [
    Locale('en'),
    // Latin script; plain "sr" would give Flutter's own texts in Cyrillic.
    Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
  ];

  String _language;
  String get language => _language;
  Locale get locale =>
      supportedLocales.firstWhere((l) => l.languageCode == _language);

  /// Whether carbs and fat are shown; they are always stored.
  bool _macros = false;
  bool get macros => _macros;

  bool _introClosed = false;
  bool get introClosed => _introClosed;

  bool _tourSeen = false;
  bool get tourDue => tourOnFirstOpen && !_tourSeen && _session != null;

  Session? _session;
  Session? get session => _session;

  SignInStep _step = SignInStep.idle;
  SignInStep get step => _step;

  SignInProblem? _problem;
  SignInProblem? get problem => _problem;

  /// Technical text of the last problem, shown small for diagnosis.
  String? problemDetail;

  Future<void> load() async {
    final saved = await repository.language();
    if (languages.containsKey(saved)) _language = saved!;
    _macros = await repository.macros();
    _introClosed = await repository.introClosed();
    _tourSeen = await repository.tourSeen();
    _session = await repository.session();
    if (_session case final s?) await sync.start(s.spreadsheetId);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!languages.containsKey(code) || code == _language) return;
    _language = code;
    notifyListeners();
    await repository.setLanguage(code);
  }

  Future<void> setMacros(bool on) async {
    _macros = on;
    notifyListeners();
    await repository.setMacros(on);
  }

  Future<void> closeIntro() async {
    _introClosed = true;
    notifyListeners();
    await repository.closeIntro();
  }

  Future<void> markTourSeen() async {
    _tourSeen = true;
    notifyListeners();
    await repository.markTourSeen();
  }

  void _set(SignInStep step, [SignInProblem? problem, Object? error]) {
    if (error != null) debugPrint('Sign-in: $problem: $error');
    _step = step;
    _problem = problem;
    problemDetail = error?.toString();
    notifyListeners();
  }

  /// Signs in and makes sure the sheet exists. The session is saved only when
  /// both succeeded, so a half-finished sign-in simply starts over.
  Future<void> signIn() async {
    if (_step != SignInStep.idle) return;
    _set(SignInStep.signingIn);
    final String? email;
    try {
      email = await signInWithGoogle();
    } catch (e) {
      return _set(SignInStep.idle, SignInProblem.signInFailed, e);
    }
    if (email == null) return _set(SignInStep.idle, SignInProblem.cancelled);

    _set(SignInStep.preparingSheet);
    try {
      final sheet = await setup.ensureSpreadsheet();
      final session = Session(email: email, spreadsheetId: sheet.spreadsheetId);
      if (sheet.created) {
        await repository.saveSession(session);
      } else {
        _set(SignInStep.restoring);
        await sync.restore(
          sheet.spreadsheetId,
          () => repository.saveSession(session),
        );
      }
      _session = session;
      await sync.start(sheet.spreadsheetId);
      _set(SignInStep.idle);
    } on IncompatibleSheetException catch (e) {
      _set(SignInStep.idle, SignInProblem.sheetIncompatible, e);
    } catch (e) {
      _set(SignInStep.idle, SignInProblem.sheetFailed, e);
    }
  }

  /// Renews an expired Google sign-in and syncs. False when the user chose
  /// another account: its Drive doesn't have this sheet.
  Future<bool> reconnect() async {
    final String? email;
    try {
      email = await signInWithGoogle();
    } catch (e) {
      debugPrint('Reconnect failed: $e');
      return true; // The sync state still says that a sign-in is needed.
    }
    if (email == null) return true;
    if (email.toLowerCase() != _session?.email.toLowerCase()) {
      await signOutOfGoogle();
      return false;
    }
    await sync.sync(pull: true);
    return true;
  }

  /// After the sheet was deleted: finds or creates another one and backs up
  /// everything on this device to it.
  Future<void> replaceSheet() async {
    final email = _session?.email;
    if (email == null) return;
    final sheet = await setup.ensureSpreadsheet();
    final session = Session(email: email, spreadsheetId: sheet.spreadsheetId);
    await sync.queueEverything();
    await repository.saveSession(session);
    _session = session;
    await sync.start(sheet.spreadsheetId);
    await sync.sync();
  }

  /// Clears this account's local data. Google being unreachable must not keep
  /// the user signed in.
  Future<void> signOut() async {
    sync.stop();
    await repository.clearAccountData();
    _session = null;
    _introClosed = false;
    _tourSeen = false;
    notifyListeners();
    try {
      await signOutOfGoogle();
    } catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
  }
}
