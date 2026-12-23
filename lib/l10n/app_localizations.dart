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

  /// No description provided for @typeStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get typeStrength;

  /// No description provided for @typeHypertrophy.
  ///
  /// In en, this message translates to:
  /// **'Hypertrophy'**
  String get typeHypertrophy;

  /// No description provided for @typeEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get typeEndurance;

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleQuads.
  ///
  /// In en, this message translates to:
  /// **'Quads'**
  String get muscleQuads;

  /// No description provided for @muscleHamstrings.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscleHamstrings;

  /// No description provided for @muscleGlutes.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscleGlutes;

  /// No description provided for @muscleCalves.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscleCalves;

  /// No description provided for @muscleCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get muscleCore;

  /// No description provided for @muscleFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get muscleFullBody;

  /// No description provided for @kindWeightReps.
  ///
  /// In en, this message translates to:
  /// **'Weight × reps'**
  String get kindWeightReps;

  /// No description provided for @kindBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get kindBodyweight;

  /// No description provided for @kindTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get kindTime;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @notSaved.
  ///
  /// In en, this message translates to:
  /// **'That wasn\'t saved. Try again.'**
  String get notSaved;

  /// No description provided for @bodyweightShort.
  ///
  /// In en, this message translates to:
  /// **'BW'**
  String get bodyweightShort;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @addedKg.
  ///
  /// In en, this message translates to:
  /// **'added kg'**
  String get addedKg;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get reps;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} set} other{{count} sets}}'**
  String setsCount(int count);

  /// No description provided for @setsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} sets'**
  String setsProgress(int done, int all);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @startEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty workout'**
  String get startEmpty;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @resumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Resume workout'**
  String get resumeWorkout;

  /// No description provided for @workout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workout;

  /// No description provided for @routines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routines;

  /// No description provided for @newRoutine.
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get newRoutine;

  /// No description provided for @routineName.
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get routineName;

  /// No description provided for @routineNameHint.
  ///
  /// In en, this message translates to:
  /// **'Push, Legs, Monday…'**
  String get routineNameHint;

  /// No description provided for @noRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your first routine'**
  String get noRoutinesTitle;

  /// No description provided for @noRoutinesBody.
  ///
  /// In en, this message translates to:
  /// **'A routine is a list of exercises. Starting it fills in what you lifted last time.'**
  String get noRoutinesBody;

  /// No description provided for @routineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get routineEmpty;

  /// No description provided for @lastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done {date}'**
  String lastDone(String date);

  /// No description provided for @neverDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get neverDone;

  /// No description provided for @editRoutine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get editRoutine;

  /// No description provided for @renameRoutine.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameRoutine;

  /// No description provided for @archiveRoutine.
  ///
  /// In en, this message translates to:
  /// **'Remove routine'**
  String get archiveRoutine;

  /// No description provided for @routineArchived.
  ///
  /// In en, this message translates to:
  /// **'Routine removed. Past workouts stay.'**
  String get routineArchived;

  /// No description provided for @exerciseRemoved.
  ///
  /// In en, this message translates to:
  /// **'Exercise removed'**
  String get exerciseRemoved;

  /// No description provided for @targetSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get targetSets;

  /// No description provided for @repsFrom.
  ///
  /// In en, this message translates to:
  /// **'Reps from'**
  String get repsFrom;

  /// No description provided for @repsTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get repsTo;

  /// No description provided for @suggestedReps.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {range} reps'**
  String suggestedReps(String range);

  /// No description provided for @useSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use suggested reps'**
  String get useSuggested;

  /// No description provided for @customReps.
  ///
  /// In en, this message translates to:
  /// **'Set my own reps'**
  String get customReps;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search in English or Serbian'**
  String get searchExercises;

  /// No description provided for @myExercises.
  ///
  /// In en, this message translates to:
  /// **'My exercises'**
  String get myExercises;

  /// No description provided for @builtInExercises.
  ///
  /// In en, this message translates to:
  /// **'From the list'**
  String get builtInExercises;

  /// No description provided for @archivedExercises.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedExercises;

  /// No description provided for @createExercise.
  ///
  /// In en, this message translates to:
  /// **'Create \"{name}\"'**
  String createExercise(String name);

  /// No description provided for @exercisePictureOf.
  ///
  /// In en, this message translates to:
  /// **'Picture of {name}'**
  String exercisePictureOf(String name);

  /// No description provided for @pictureCredit.
  ///
  /// In en, this message translates to:
  /// **'Picture: {author}, {license}, via wger.de. Resized.'**
  String pictureCredit(String author, String license);

  /// No description provided for @newExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get newExercise;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @nameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Name in English'**
  String get nameEnglish;

  /// No description provided for @nameSerbian.
  ///
  /// In en, this message translates to:
  /// **'Name in Serbian'**
  String get nameSerbian;

  /// No description provided for @otherNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. Without it, the other name is used.'**
  String get otherNameOptional;

  /// No description provided for @nameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameNeeded;

  /// No description provided for @muscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get muscleGroup;

  /// No description provided for @measuredIn.
  ///
  /// In en, this message translates to:
  /// **'Measured in'**
  String get measuredIn;

  /// No description provided for @kindLocked.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be changed once the exercise is used.'**
  String get kindLocked;

  /// No description provided for @usualTraining.
  ///
  /// In en, this message translates to:
  /// **'Usual training type'**
  String get usualTraining;

  /// No description provided for @weightStep.
  ///
  /// In en, this message translates to:
  /// **'Weight step (kg)'**
  String get weightStep;

  /// No description provided for @weightStepBad.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0.'**
  String get weightStepBad;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get unarchive;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @repsShort.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get repsShort;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get lastTime;

  /// No description provided for @lastTimeOther.
  ///
  /// In en, this message translates to:
  /// **'Last ({type})'**
  String lastTimeOther(String type);

  /// No description provided for @setOf.
  ///
  /// In en, this message translates to:
  /// **'Set {number} of {all}'**
  String setOf(int number, int all);

  /// No description provided for @warmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get warmup;

  /// No description provided for @warmupShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get warmupShort;

  /// No description provided for @warmupToggle.
  ///
  /// In en, this message translates to:
  /// **'Set {number}, tap to switch warm-up'**
  String warmupToggle(int number);

  /// No description provided for @setDone.
  ///
  /// In en, this message translates to:
  /// **'Set {number} done'**
  String setDone(int number);

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log set'**
  String get logSet;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less {what}'**
  String less(String what);

  /// No description provided for @moreOf.
  ///
  /// In en, this message translates to:
  /// **'More {what}'**
  String moreOf(String what);

  /// No description provided for @closePad.
  ///
  /// In en, this message translates to:
  /// **'Close number pad'**
  String get closePad;

  /// No description provided for @deleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get deleteDigit;

  /// No description provided for @addSet.
  ///
  /// In en, this message translates to:
  /// **'+ Set'**
  String get addSet;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swap;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @deleteSet.
  ///
  /// In en, this message translates to:
  /// **'Delete set {number}'**
  String deleteSet(int number);

  /// No description provided for @setDeleted.
  ///
  /// In en, this message translates to:
  /// **'Set deleted'**
  String get setDeleted;

  /// No description provided for @removeExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get removeExercise;

  /// No description provided for @emptyWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you training?'**
  String get emptyWorkoutTitle;

  /// No description provided for @emptyWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first exercise.'**
  String get emptyWorkoutBody;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get finishWorkout;

  /// No description provided for @finishTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} done'**
  String finishTitle(String name);

  /// No description provided for @nothingLogged.
  ///
  /// In en, this message translates to:
  /// **'No sets logged yet'**
  String get nothingLogged;

  /// No description provided for @nothingLoggedBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep training or discard this workout.'**
  String get nothingLoggedBody;

  /// No description provided for @openSetsDropped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} open set won\'t be saved} other{{count} open sets won\'t be saved}}'**
  String openSetsDropped(int count);

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'duration'**
  String get duration;

  /// No description provided for @setsLabel.
  ///
  /// In en, this message translates to:
  /// **'sets'**
  String get setsLabel;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'volume'**
  String get volume;

  /// No description provided for @howItFelt.
  ///
  /// In en, this message translates to:
  /// **'How it felt (optional)'**
  String get howItFelt;

  /// No description provided for @feelingLow.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get feelingLow;

  /// No description provided for @feelingHigh.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get feelingHigh;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get description;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Slept badly, but bench felt strong'**
  String get descriptionHint;

  /// No description provided for @saveWorkout.
  ///
  /// In en, this message translates to:
  /// **'Save workout'**
  String get saveWorkout;

  /// No description provided for @keepTraining.
  ///
  /// In en, this message translates to:
  /// **'Keep training'**
  String get keepTraining;

  /// No description provided for @discardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get discardWorkout;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this workout?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'Its logged sets will be deleted.'**
  String get discardBody;

  /// No description provided for @updateRoutine.
  ///
  /// In en, this message translates to:
  /// **'Save today\'s changes to the routine'**
  String get updateRoutine;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get newRecord;

  /// No description provided for @recordOneRepMax.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg estimated 1RM (was {previous})'**
  String recordOneRepMax(String kg, String previous);

  /// No description provided for @recordReps.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String recordReps(String reps);

  /// No description provided for @recordRepsAdded.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps with +{kg} kg'**
  String recordRepsAdded(String reps, String kg);

  /// No description provided for @recordTime.
  ///
  /// In en, this message translates to:
  /// **'{time} (was {previous})'**
  String recordTime(String time, String previous);

  /// No description provided for @noHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet'**
  String get noHistoryTitle;

  /// No description provided for @noHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Finished workouts show up here.'**
  String get noHistoryBody;

  /// No description provided for @noWorkoutsMonth.
  ///
  /// In en, this message translates to:
  /// **'No workouts this month'**
  String get noWorkoutsMonth;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @repeatWorkout.
  ///
  /// In en, this message translates to:
  /// **'Do it again'**
  String get repeatWorkout;

  /// No description provided for @editWorkout.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editWorkout;

  /// No description provided for @deleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete workout'**
  String get deleteWorkout;

  /// No description provided for @workoutDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted'**
  String get workoutDeleted;

  /// No description provided for @finishCurrentFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish the workout in progress first.'**
  String get finishCurrentFirst;

  /// No description provided for @feltLabel.
  ///
  /// In en, this message translates to:
  /// **'Felt {value} of 5'**
  String feltLabel(int value);

  /// No description provided for @repRanges.
  ///
  /// In en, this message translates to:
  /// **'Suggested reps'**
  String get repRanges;

  /// No description provided for @repRangesBody.
  ///
  /// In en, this message translates to:
  /// **'Shown during a workout and used to fill in new exercises.'**
  String get repRangesBody;

  /// No description provided for @noUpperLimit.
  ///
  /// In en, this message translates to:
  /// **'No upper limit'**
  String get noUpperLimit;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get sync;

  /// No description provided for @syncOk.
  ///
  /// In en, this message translates to:
  /// **'Everything is backed up to your Google Sheet.'**
  String get syncOk;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} change is waiting to be backed up.} other{{count} changes are waiting to be backed up.}}'**
  String syncPending(int count);

  /// No description provided for @syncSafe.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe on this device.'**
  String get syncSafe;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get syncRunning;

  /// No description provided for @syncLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String syncLast(String time);

  /// No description provided for @syncUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Google can\'t be reached. TrainWise will try again by itself.'**
  String get syncUnreachable;

  /// No description provided for @syncSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google needs you to sign in again.'**
  String get syncSignIn;

  /// No description provided for @syncMissing.
  ///
  /// In en, this message translates to:
  /// **'Your TrainWise sheet was deleted or is in the trash. You can restore it in Drive, or create a new one from the data on this device.'**
  String get syncMissing;

  /// No description provided for @syncIncompatible.
  ///
  /// In en, this message translates to:
  /// **'Your sheet doesn\'t match this version of the app. Update the app.'**
  String get syncIncompatible;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get syncNow;

  /// No description provided for @syncReconnect.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get syncReconnect;

  /// No description provided for @syncNewSheet.
  ///
  /// In en, this message translates to:
  /// **'Create a new sheet'**
  String get syncNewSheet;

  /// No description provided for @syncWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'That is a different Google account. Sign in with {email}.'**
  String syncWrongAccount(String email);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @loginRestoring.
  ///
  /// In en, this message translates to:
  /// **'Getting your data from the sheet…'**
  String get loginRestoring;

  /// No description provided for @signOutPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} change isn\'t in your Google Sheet yet and will be lost.} other{{count} changes aren\'t in your Google Sheet yet and will be lost.}}'**
  String signOutPending(int count);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @workoutsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} workout} other{{count} workouts}}'**
  String workoutsCount(int count);

  /// No description provided for @workoutsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} workouts'**
  String workoutsOf(int done, int target);

  /// No description provided for @weekStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-week streak'**
  String weekStreak(int count);

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextUp(String name);

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @overallStrength.
  ///
  /// In en, this message translates to:
  /// **'Overall strength'**
  String get overallStrength;

  /// No description provided for @sinceDate.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String sinceDate(String date);

  /// No description provided for @allExercisesEstimated.
  ///
  /// In en, this message translates to:
  /// **'All exercises, estimated'**
  String get allExercisesEstimated;

  /// No description provided for @strengthSoon.
  ///
  /// In en, this message translates to:
  /// **'Shows up after two weeks of training.'**
  String get strengthSoon;

  /// No description provided for @bodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bodyWeight;

  /// No description provided for @logWeight.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get logWeight;

  /// No description provided for @weightShort.
  ///
  /// In en, this message translates to:
  /// **'+ Weight'**
  String get weightShort;

  /// No description provided for @sevenDayAverage.
  ///
  /// In en, this message translates to:
  /// **'7-day average'**
  String get sevenDayAverage;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get average;

  /// No description provided for @noWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first weight'**
  String get noWeightTitle;

  /// No description provided for @noWeightBody.
  ///
  /// In en, this message translates to:
  /// **'The 7-day average smooths out daily ups and downs.'**
  String get noWeightBody;

  /// No description provided for @nothingInRange.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period'**
  String get nothingInRange;

  /// No description provided for @inPeriod.
  ///
  /// In en, this message translates to:
  /// **'{change} in this period'**
  String inPeriod(String change);

  /// No description provided for @valueBetween.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}.'**
  String valueBetween(String min, String max);

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @moreMeasurements.
  ///
  /// In en, this message translates to:
  /// **'More measurements'**
  String get moreMeasurements;

  /// No description provided for @moreMeasurementsBody.
  ///
  /// In en, this message translates to:
  /// **'Smart-scale values and body sizes'**
  String get moreMeasurementsBody;

  /// No description provided for @addMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Add measurements'**
  String get addMeasurements;

  /// No description provided for @fillWhatYouHave.
  ///
  /// In en, this message translates to:
  /// **'Fill in only what you measured.'**
  String get fillWhatYouHave;

  /// No description provided for @bodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get bodyFat;

  /// No description provided for @fatMass.
  ///
  /// In en, this message translates to:
  /// **'Fat mass'**
  String get fatMass;

  /// No description provided for @muscleMass.
  ///
  /// In en, this message translates to:
  /// **'Skeletal muscle'**
  String get muscleMass;

  /// No description provided for @bodyWater.
  ///
  /// In en, this message translates to:
  /// **'Body water'**
  String get bodyWater;

  /// No description provided for @metabolism.
  ///
  /// In en, this message translates to:
  /// **'Basal metabolic rate'**
  String get metabolism;

  /// No description provided for @waist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get waist;

  /// No description provided for @arm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get arm;

  /// No description provided for @thigh.
  ///
  /// In en, this message translates to:
  /// **'Thigh'**
  String get thigh;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @bmiFromHeight.
  ///
  /// In en, this message translates to:
  /// **'BMI, from height and weight'**
  String get bmiFromHeight;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get goalDeleted;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get deleteGoal;

  /// No description provided for @noGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your first goal'**
  String get noGoalsTitle;

  /// No description provided for @noGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'A lift, a body weight or workouts a week.'**
  String get noGoalsBody;

  /// No description provided for @goalLift.
  ///
  /// In en, this message translates to:
  /// **'Lift'**
  String get goalLift;

  /// No description provided for @goalWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get goalWeekly;

  /// No description provided for @goalWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight {kg} kg'**
  String goalWeight(String kg);

  /// No description provided for @goalWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} workout a week} other{{count} workouts a week}}'**
  String goalWorkouts(int count);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get goalReached;

  /// No description provided for @nowKg.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg now'**
  String nowKg(String kg);

  /// No description provided for @repsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} reps'**
  String repsOf(String done, String target);

  /// No description provided for @countOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target}'**
  String countOf(String done, String target);

  /// No description provided for @oneRepMaxOf.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM {now} of {target} kg'**
  String oneRepMaxOf(String now, String target);

  /// No description provided for @noSetsYet.
  ///
  /// In en, this message translates to:
  /// **'No sets logged for this yet'**
  String get noSetsYet;

  /// No description provided for @projection.
  ///
  /// In en, this message translates to:
  /// **'Projection at this pace: {date}'**
  String projection(String date);

  /// No description provided for @targetDay.
  ///
  /// In en, this message translates to:
  /// **'Target date: {date}'**
  String targetDay(String date);

  /// No description provided for @targetDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get targetDateOptional;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @chooseExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose an exercise'**
  String get chooseExercise;

  /// No description provided for @noTimeGoals.
  ///
  /// In en, this message translates to:
  /// **'Timed exercises can\'t have a goal yet. Choose another one.'**
  String get noTimeGoals;

  /// No description provided for @anyType.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyType;

  /// No description provided for @goalTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'Strength and Any compare estimated 1RM. Other types, and bodyweight exercises, count the most reps at this kg or more.'**
  String get goalTypeHelp;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight (kg)'**
  String get targetWeight;

  /// No description provided for @currentWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight now (kg)'**
  String get currentWeight;

  /// No description provided for @workoutsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Workouts a week'**
  String get workoutsPerWeek;

  /// No description provided for @kgField.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get kgField;

  /// No description provided for @addedKgField.
  ///
  /// In en, this message translates to:
  /// **'Added kg (0 for none)'**
  String get addedKgField;

  /// No description provided for @repsField.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get repsField;

  /// No description provided for @noChartsTitle.
  ///
  /// In en, this message translates to:
  /// **'No charts yet'**
  String get noChartsTitle;

  /// No description provided for @noChartsBody.
  ///
  /// In en, this message translates to:
  /// **'They fill in as you finish workouts.'**
  String get noChartsBody;

  /// No description provided for @rangeMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}M'**
  String rangeMonths(int count);

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get rangeYear;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rangeAll;

  /// No description provided for @allExercises.
  ///
  /// In en, this message translates to:
  /// **'All exercises'**
  String get allExercises;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @exercisesBehind.
  ///
  /// In en, this message translates to:
  /// **'See each exercise'**
  String get exercisesBehind;

  /// No description provided for @strengthHow.
  ///
  /// In en, this message translates to:
  /// **'Average change in estimated 1RM of your exercises, week by week.'**
  String get strengthHow;

  /// No description provided for @enduranceNoStrength.
  ///
  /// In en, this message translates to:
  /// **'Endurance sets don\'t count toward estimated strength.'**
  String get enduranceNoStrength;

  /// No description provided for @estimatedMax.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM, best set of the day'**
  String get estimatedMax;

  /// No description provided for @mostReps.
  ///
  /// In en, this message translates to:
  /// **'Most reps in a set'**
  String get mostReps;

  /// No description provided for @longestSet.
  ///
  /// In en, this message translates to:
  /// **'Longest set'**
  String get longestSet;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get perWeek;

  /// No description provided for @workoutsMetric.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workoutsMetric;

  /// No description provided for @repsMetric.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get repsMetric;

  /// No description provided for @volumeMetric.
  ///
  /// In en, this message translates to:
  /// **'Volume (kg × reps)'**
  String get volumeMetric;

  /// No description provided for @averageKg.
  ///
  /// In en, this message translates to:
  /// **'Average kg'**
  String get averageKg;

  /// No description provided for @trendNote.
  ///
  /// In en, this message translates to:
  /// **'Dashed line: trend without the current week'**
  String get trendNote;

  /// No description provided for @typeShare.
  ///
  /// In en, this message translates to:
  /// **'Working sets by training type'**
  String get typeShare;

  /// No description provided for @muscleSets.
  ///
  /// In en, this message translates to:
  /// **'Sets per muscle group, weekly average'**
  String get muscleSets;

  /// No description provided for @exerciseChanges.
  ///
  /// In en, this message translates to:
  /// **'Change by exercise'**
  String get exerciseChanges;

  /// No description provided for @chartSummary.
  ///
  /// In en, this message translates to:
  /// **'Chart: {first} to {last}'**
  String chartSummary(String first, String last);

  /// No description provided for @oneRepMaxChange.
  ///
  /// In en, this message translates to:
  /// **'1RM {first} kg, now {last} kg'**
  String oneRepMaxChange(String first, String last);

  /// No description provided for @trainingTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Training type'**
  String get trainingTypeLabel;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @kcal.
  ///
  /// In en, this message translates to:
  /// **'Kcal'**
  String get kcal;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @proteinAmount.
  ///
  /// In en, this message translates to:
  /// **'{g} g protein'**
  String proteinAmount(String g);

  /// No description provided for @kcalAmount.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String kcalAmount(String value);

  /// No description provided for @carbsAmount.
  ///
  /// In en, this message translates to:
  /// **'{g} g carbs'**
  String carbsAmount(String g);

  /// No description provided for @fatAmount.
  ///
  /// In en, this message translates to:
  /// **'{g} g fat'**
  String fatAmount(String g);

  /// No description provided for @setTarget.
  ///
  /// In en, this message translates to:
  /// **'Set target'**
  String get setTarget;

  /// No description provided for @ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {value}'**
  String ofTarget(String value);

  /// No description provided for @nearTarget.
  ///
  /// In en, this message translates to:
  /// **'near {value}'**
  String nearTarget(String value);

  /// No description provided for @showMacros.
  ///
  /// In en, this message translates to:
  /// **'Show carbs and fat'**
  String get showMacros;

  /// No description provided for @stateRaw.
  ///
  /// In en, this message translates to:
  /// **'raw'**
  String get stateRaw;

  /// No description provided for @stateCooked.
  ///
  /// In en, this message translates to:
  /// **'cooked'**
  String get stateCooked;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'ready to eat'**
  String get stateReady;

  /// No description provided for @pieceShort.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get pieceShort;

  /// No description provided for @unitGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get unitGrams;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get unitPieces;

  /// No description provided for @addFood.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get addFood;

  /// No description provided for @chooseFood.
  ///
  /// In en, this message translates to:
  /// **'Choose a food'**
  String get chooseFood;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @nameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameOptional;

  /// No description provided for @enterProteinOrKcal.
  ///
  /// In en, this message translates to:
  /// **'Enter protein, kcal or both.'**
  String get enterProteinOrKcal;

  /// No description provided for @proteinImplausible.
  ///
  /// In en, this message translates to:
  /// **'Check the numbers: this much protein has more kcal than that.'**
  String get proteinImplausible;

  /// No description provided for @proteinTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Over 500 g of protein in a day. Check the entries.'**
  String get proteinTooHigh;

  /// No description provided for @tapToLog.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get tapToLog;

  /// No description provided for @holdForAmount.
  ///
  /// In en, this message translates to:
  /// **'Hold for another amount'**
  String get holdForAmount;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Another amount'**
  String get otherAmount;

  /// No description provided for @logged.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String logged(String name);

  /// No description provided for @eaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get eaten;

  /// No description provided for @nothingEaten.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged for this day'**
  String get nothingEaten;

  /// No description provided for @copyDay.
  ///
  /// In en, this message translates to:
  /// **'Copy from {date}'**
  String copyDay(String date);

  /// No description provided for @dayCopied.
  ///
  /// In en, this message translates to:
  /// **'Day copied'**
  String get dayCopied;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @foodAverages.
  ///
  /// In en, this message translates to:
  /// **'Protein and kcal over time'**
  String get foodAverages;

  /// No description provided for @averageNote.
  ///
  /// In en, this message translates to:
  /// **'Only logged days count. Today is left out until it is over. The line is the 7-day average.'**
  String get averageNote;

  /// No description provided for @averageOfDays.
  ///
  /// In en, this message translates to:
  /// **'average of logged days ({logged} of {all})'**
  String averageOfDays(int logged, int all);

  /// No description provided for @averageLogged.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: {value} on average, {count, plural, one{{count} day logged} other{{count} days logged}}'**
  String averageLogged(String value, int count);

  /// No description provided for @todayAmount.
  ///
  /// In en, this message translates to:
  /// **'{value} today'**
  String todayAmount(String value);

  /// No description provided for @goalProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein {g} g a day'**
  String goalProtein(String g);

  /// No description provided for @goalKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal a day'**
  String goalKcal(String value);

  /// No description provided for @proteinTarget.
  ///
  /// In en, this message translates to:
  /// **'Protein a day (g)'**
  String get proteinTarget;

  /// No description provided for @kcalTarget.
  ///
  /// In en, this message translates to:
  /// **'Kcal a day'**
  String get kcalTarget;

  /// No description provided for @kcalTargetHelp.
  ///
  /// In en, this message translates to:
  /// **'A number to land near: within 10% counts.'**
  String get kcalTargetHelp;

  /// No description provided for @myFoods.
  ///
  /// In en, this message translates to:
  /// **'My foods and meals'**
  String get myFoods;

  /// No description provided for @builtInFoods.
  ///
  /// In en, this message translates to:
  /// **'From the list'**
  String get builtInFoods;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @searchInCategory.
  ///
  /// In en, this message translates to:
  /// **'Search in {category}'**
  String searchInCategory(String category);

  /// No description provided for @searchInAll.
  ///
  /// In en, this message translates to:
  /// **'Search in all'**
  String get searchInAll;

  /// No description provided for @foodMeals.
  ///
  /// In en, this message translates to:
  /// **'My meals'**
  String get foodMeals;

  /// No description provided for @foodMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get foodMeat;

  /// No description provided for @foodFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get foodFish;

  /// No description provided for @foodEggsDairy.
  ///
  /// In en, this message translates to:
  /// **'Eggs and dairy'**
  String get foodEggsDairy;

  /// No description provided for @foodGrains.
  ///
  /// In en, this message translates to:
  /// **'Grains'**
  String get foodGrains;

  /// No description provided for @foodVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get foodVegetables;

  /// No description provided for @foodFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get foodFruit;

  /// No description provided for @foodLegumesNuts.
  ///
  /// In en, this message translates to:
  /// **'Legumes and nuts'**
  String get foodLegumesNuts;

  /// No description provided for @foodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get foodOther;

  /// No description provided for @archivedFoods.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedFoods;

  /// No description provided for @newFood.
  ///
  /// In en, this message translates to:
  /// **'New food'**
  String get newFood;

  /// No description provided for @editFood.
  ///
  /// In en, this message translates to:
  /// **'Edit food'**
  String get editFood;

  /// No description provided for @foodName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get foodName;

  /// No description provided for @valuesPer.
  ///
  /// In en, this message translates to:
  /// **'Values below are for'**
  String get valuesPer;

  /// No description provided for @usualPortion.
  ///
  /// In en, this message translates to:
  /// **'Usual portion'**
  String get usualPortion;

  /// No description provided for @pieceWeight.
  ///
  /// In en, this message translates to:
  /// **'One piece'**
  String get pieceWeight;

  /// No description provided for @pastDaysStay.
  ///
  /// In en, this message translates to:
  /// **'Changes apply from now on. Logged days keep their numbers.'**
  String get pastDaysStay;

  /// No description provided for @meal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get meal;

  /// No description provided for @newMeal.
  ///
  /// In en, this message translates to:
  /// **'New meal'**
  String get newMeal;

  /// No description provided for @newMealBody.
  ///
  /// In en, this message translates to:
  /// **'Several foods, added with one tap'**
  String get newMealBody;

  /// No description provided for @editMeal.
  ///
  /// In en, this message translates to:
  /// **'Edit meal'**
  String get editMeal;

  /// No description provided for @deleteMeal.
  ///
  /// In en, this message translates to:
  /// **'Delete meal'**
  String get deleteMeal;

  /// No description provided for @mealDeleted.
  ///
  /// In en, this message translates to:
  /// **'Meal deleted'**
  String get mealDeleted;

  /// No description provided for @mealName.
  ///
  /// In en, this message translates to:
  /// **'Meal name'**
  String get mealName;

  /// No description provided for @mealEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one food.'**
  String get mealEmpty;

  /// No description provided for @foodSource.
  ///
  /// In en, this message translates to:
  /// **'Values of the listed foods: U.S. Department of Agriculture, Agricultural Research Service, FoodData Central.'**
  String get foodSource;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'First steps'**
  String get getStarted;

  /// No description provided for @introTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a protein or kcal target'**
  String get introTarget;

  /// No description provided for @introInstall.
  ///
  /// In en, this message translates to:
  /// **'Put TrainWise on your home screen'**
  String get introInstall;

  /// No description provided for @introInstallBody.
  ///
  /// In en, this message translates to:
  /// **'Open the browser menu and choose “Add to Home screen” or “Install app”. TrainWise then opens like any other app, and the browser is less likely to delete its data.'**
  String get introInstallBody;

  /// No description provided for @readyRoutines.
  ///
  /// In en, this message translates to:
  /// **'Ready routines'**
  String get readyRoutines;

  /// No description provided for @readyRoutinesBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one to start from. You can change everything in it.'**
  String get readyRoutinesBody;

  /// No description provided for @showTour.
  ///
  /// In en, this message translates to:
  /// **'Show intro'**
  String get showTour;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get tourStart;

  /// No description provided for @tourPage.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String tourPage(int current, int total);

  /// No description provided for @tourTrainTitle.
  ///
  /// In en, this message translates to:
  /// **'Train fast'**
  String get tourTrainTitle;

  /// No description provided for @tourTrainBody.
  ///
  /// In en, this message translates to:
  /// **'Build routines, log each set in a few taps with the number pad, and let the rest timer count for you.'**
  String get tourTrainBody;

  /// No description provided for @tourExercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get tourExercisesTitle;

  /// No description provided for @tourExercisesBody.
  ///
  /// In en, this message translates to:
  /// **'A library with pictures for every move, and your own exercises when something is missing.'**
  String get tourExercisesBody;

  /// No description provided for @tourFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get tourFoodTitle;

  /// No description provided for @tourFoodBody.
  ///
  /// In en, this message translates to:
  /// **'Built-in foods, your own meals and quick add. Protein and kcal rings show how far you are today.'**
  String get tourFoodBody;

  /// No description provided for @tourBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Body and goals'**
  String get tourBodyTitle;

  /// No description provided for @tourBodyBody.
  ///
  /// In en, this message translates to:
  /// **'Log weight and measurements, set goals and see a forecast of when you will reach them.'**
  String get tourBodyBody;

  /// No description provided for @tourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress and backup'**
  String get tourProgressTitle;

  /// No description provided for @tourProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Charts and a strength trend. Everything is saved on this device first, works offline and is backed up to a Google Sheet in your Drive.'**
  String get tourProgressBody;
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
