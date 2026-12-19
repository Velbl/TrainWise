import 'package:flutter/widgets.dart';

import '../data/open_database.dart';
import '../services/sheet_setup_service.dart';
import '../services/train_repository.dart';

enum SignInStep { idle, signingIn, preparingSheet }

enum SignInProblem { cancelled, signInFailed, sheetFailed, sheetIncompatible }

/// Language, session and sign-in for the whole app.
class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.storage,
    required this.signInWithGoogle,
    required this.signOutOfGoogle,
    required this.setup,
    required String deviceLanguage,
  }) : _language = languages.containsKey(deviceLanguage)
           ? deviceLanguage
           : 'en';

  final TrainRepository repository;
  final StorageInfo storage;
  final SheetSetupService setup;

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
    _session = await repository.session();
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!languages.containsKey(code) || code == _language) return;
    _language = code;
    notifyListeners();
    await repository.setLanguage(code);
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
      await repository.saveSession(session);
      _session = session;
      _set(SignInStep.idle);
    } on IncompatibleSheetException catch (e) {
      _set(SignInStep.idle, SignInProblem.sheetIncompatible, e);
    } catch (e) {
      _set(SignInStep.idle, SignInProblem.sheetFailed, e);
    }
  }

  /// Clears this account's local data. Google being unreachable must not keep
  /// the user signed in.
  Future<void> signOut() async {
    await repository.clearAccountData();
    _session = null;
    notifyListeners();
    try {
      await signOutOfGoogle();
    } catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
  }
}
