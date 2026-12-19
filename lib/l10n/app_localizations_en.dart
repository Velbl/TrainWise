// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navTrain => 'Train';

  @override
  String get navFood => 'Food';

  @override
  String get navHome => 'Home';

  @override
  String get navBody => 'Body';

  @override
  String get navProgress => 'Progress';

  @override
  String get segWorkout => 'Workout';

  @override
  String get segHistory => 'History';

  @override
  String get segGoals => 'Goals';

  @override
  String get segCharts => 'Charts';

  @override
  String comingPhase(int phase) {
    return 'Coming in phase $phase';
  }

  @override
  String get soonWorkout => 'Routines and the active workout will be here.';

  @override
  String get soonHistory => 'Your past workouts will be here.';

  @override
  String get soonFood => 'Today\'s protein and calories will be here.';

  @override
  String get soonBody => 'Your weight and its 7-day average will be here.';

  @override
  String get soonGoals =>
      'Your strength, weight and consistency goals will be here.';

  @override
  String get soonCharts => 'Your overall strength trend will be here.';

  @override
  String get soonHome => 'Today at a glance will be here.';

  @override
  String get loginTaglineA => 'Track Training. ';

  @override
  String get loginTaglineB => 'Wisely.';

  @override
  String get loginContinueGoogle => 'Continue with Google';

  @override
  String get loginSigningIn => 'Signing in…';

  @override
  String get loginPreparingSheet => 'Finding or creating your TrainWise sheet…';

  @override
  String get loginNote =>
      'TrainWise saves your data on this device and keeps a backup in a Google Sheet in your Drive. It can\'t see your other files.';

  @override
  String get loginCancelled => 'Sign-in was closed before it finished.';

  @override
  String get loginFailed =>
      'Sign-in didn\'t work. Check your connection and try again.';

  @override
  String get loginSheetFailed =>
      'Your TrainWise sheet couldn\'t be checked, so nothing was created. Try again.';

  @override
  String get loginSheetIncompatible =>
      'Your TrainWise sheet doesn\'t match this version of the app. Update the app and try again.';

  @override
  String get storageNone =>
      'This browser can\'t save data, for example in a private window. Open TrainWise in a normal Chrome window.';

  @override
  String get startFailedTitle => 'Your data couldn\'t be opened';

  @override
  String get startFailedBody =>
      'Nothing was deleted. Close TrainWise completely and open it again.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get deviceCheck => 'Device check';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'Data on this device will be removed. Your Google Sheet stays in your Drive.';

  @override
  String get cancel => 'Cancel';

  @override
  String get checkIntro =>
      'Save a test record, close the app completely, turn on airplane mode and open it again. The record must still be here.';

  @override
  String get checkSave => 'Save a test record';

  @override
  String get checkSaveFailed => 'The test record wasn\'t saved.';

  @override
  String checkRecords(int count) {
    return 'Saved test records: $count';
  }

  @override
  String checkLast(String time) {
    return 'Last saved: $time';
  }

  @override
  String checkDuration(int ms) {
    return 'Saving took $ms ms';
  }

  @override
  String checkStorage(String kind) {
    return 'Storage: $kind';
  }

  @override
  String checkProtected(String value) {
    return 'Protected from automatic cleanup: $value';
  }

  @override
  String checkVersion(String version) {
    return 'Version: $version';
  }

  @override
  String get yes => 'yes';

  @override
  String get no => 'no';
}
