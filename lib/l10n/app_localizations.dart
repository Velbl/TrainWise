import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sr'),
  ];

  /// No description provided for @navTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get navTrain;

  /// No description provided for @navFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get navFood;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get navBody;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @segWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get segWorkout;

  /// No description provided for @segHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get segHistory;

  /// No description provided for @segGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get segGoals;

  /// No description provided for @segCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get segCharts;

  /// No description provided for @comingPhase.
  ///
  /// In en, this message translates to:
  /// **'Coming in phase {phase}'**
  String comingPhase(int phase);

  /// No description provided for @soonWorkout.
  ///
  /// In en, this message translates to:
  /// **'Routines and the active workout will be here.'**
  String get soonWorkout;

  /// No description provided for @soonHistory.
  ///
  /// In en, this message translates to:
  /// **'Your past workouts will be here.'**
  String get soonHistory;

  /// No description provided for @soonFood.
  ///
  /// In en, this message translates to:
  /// **'Today\'s protein and calories will be here.'**
  String get soonFood;

  /// No description provided for @soonBody.
  ///
  /// In en, this message translates to:
  /// **'Your weight and its 7-day average will be here.'**
  String get soonBody;

  /// No description provided for @soonGoals.
  ///
  /// In en, this message translates to:
  /// **'Your strength, weight and consistency goals will be here.'**
  String get soonGoals;

  /// No description provided for @soonCharts.
  ///
  /// In en, this message translates to:
  /// **'Your overall strength trend will be here.'**
  String get soonCharts;

  /// No description provided for @soonHome.
  ///
  /// In en, this message translates to:
  /// **'Today at a glance will be here.'**
  String get soonHome;

  /// No description provided for @loginTaglineA.
  ///
  /// In en, this message translates to:
  /// **'Track Training. '**
  String get loginTaglineA;

  /// No description provided for @loginTaglineB.
  ///
  /// In en, this message translates to:
  /// **'Wisely.'**
  String get loginTaglineB;

  /// No description provided for @loginContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginContinueGoogle;

  /// No description provided for @loginSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get loginSigningIn;

  /// No description provided for @loginPreparingSheet.
  ///
  /// In en, this message translates to:
  /// **'Finding or creating your TrainWise sheet…'**
  String get loginPreparingSheet;

  /// No description provided for @loginNote.
  ///
  /// In en, this message translates to:
  /// **'TrainWise saves your data on this device and keeps a backup in a Google Sheet in your Drive. It can\'t see your other files.'**
  String get loginNote;

  /// No description provided for @loginCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was closed before it finished.'**
  String get loginCancelled;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Check your connection and try again.'**
  String get loginFailed;

  /// No description provided for @loginSheetFailed.
  ///
  /// In en, this message translates to:
  /// **'Your TrainWise sheet couldn\'t be checked, so nothing was created. Try again.'**
  String get loginSheetFailed;

  /// No description provided for @loginSheetIncompatible.
  ///
  /// In en, this message translates to:
  /// **'Your TrainWise sheet doesn\'t match this version of the app. Update the app and try again.'**
  String get loginSheetIncompatible;

  /// No description provided for @storageNone.
  ///
  /// In en, this message translates to:
  /// **'This browser can\'t save data, for example in a private window. Open TrainWise in a normal Chrome window.'**
  String get storageNone;

  /// No description provided for @startFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data couldn\'t be opened'**
  String get startFailedTitle;

  /// No description provided for @startFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted. Close TrainWise completely and open it again.'**
  String get startFailedBody;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @deviceCheck.
  ///
  /// In en, this message translates to:
  /// **'Device check'**
  String get deviceCheck;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Data on this device will be removed. Your Google Sheet stays in your Drive.'**
  String get signOutBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @checkIntro.
  ///
  /// In en, this message translates to:
  /// **'Save a test record, close the app completely, turn on airplane mode and open it again. The record must still be here.'**
  String get checkIntro;

  /// No description provided for @checkSave.
  ///
  /// In en, this message translates to:
  /// **'Save a test record'**
  String get checkSave;

  /// No description provided for @checkSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The test record wasn\'t saved.'**
  String get checkSaveFailed;

  /// No description provided for @checkRecords.
  ///
  /// In en, this message translates to:
  /// **'Saved test records: {count}'**
  String checkRecords(int count);

  /// No description provided for @checkLast.
  ///
  /// In en, this message translates to:
  /// **'Last saved: {time}'**
  String checkLast(String time);

  /// No description provided for @checkDuration.
  ///
  /// In en, this message translates to:
  /// **'Saving took {ms} ms'**
  String checkDuration(int ms);

  /// No description provided for @checkStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage: {kind}'**
  String checkStorage(String kind);

  /// No description provided for @checkProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected from automatic cleanup: {value}'**
  String checkProtected(String value);

  /// No description provided for @checkVersion.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String checkVersion(String version);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get no;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sr':
      return AppLocalizationsSr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
