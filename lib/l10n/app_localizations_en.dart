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

  @override
  String get typeStrength => 'Strength';

  @override
  String get typeHypertrophy => 'Hypertrophy';

  @override
  String get typeEndurance => 'Endurance';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleQuads => 'Quads';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleCore => 'Core';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get kindWeightReps => 'Weight × reps';

  @override
  String get kindBodyweight => 'Body weight';

  @override
  String get kindTime => 'Time';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get more => 'More';

  @override
  String get notSaved => 'That wasn\'t saved. Try again.';

  @override
  String get bodyweightShort => 'BW';

  @override
  String get kg => 'kg';

  @override
  String get addedKg => 'added kg';

  @override
  String get reps => 'reps';

  @override
  String get seconds => 'seconds';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '$count set',
    );
    return '$_temp0';
  }

  @override
  String setsProgress(int done, int all) {
    return '$done of $all sets';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get startEmpty => 'Empty workout';

  @override
  String get start => 'Start';

  @override
  String get resumeWorkout => 'Resume workout';

  @override
  String get workout => 'Workout';

  @override
  String get routines => 'Routines';

  @override
  String get newRoutine => 'New routine';

  @override
  String get routineName => 'Routine name';

  @override
  String get routineNameHint => 'Push, Legs, Monday…';

  @override
  String get noRoutinesTitle => 'Plan your first routine';

  @override
  String get noRoutinesBody =>
      'A routine is a list of exercises. Starting it fills in what you lifted last time.';

  @override
  String get routineEmpty => 'No exercises yet';

  @override
  String lastDone(String date) {
    return 'Last done $date';
  }

  @override
  String get neverDone => 'Not done yet';

  @override
  String get editRoutine => 'Edit routine';

  @override
  String get renameRoutine => 'Rename';

  @override
  String get archiveRoutine => 'Remove routine';

  @override
  String get routineArchived => 'Routine removed. Past workouts stay.';

  @override
  String get exerciseRemoved => 'Exercise removed';

  @override
  String get targetSets => 'Sets';

  @override
  String get repsFrom => 'Reps from';

  @override
  String get repsTo => 'to';

  @override
  String suggestedReps(String range) {
    return 'Suggested: $range reps';
  }

  @override
  String get useSuggested => 'Use suggested reps';

  @override
  String get customReps => 'Set my own reps';

  @override
  String get exercises => 'Exercises';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get searchExercises => 'Search in English or Serbian';

  @override
  String get myExercises => 'My exercises';

  @override
  String get builtInExercises => 'From the list';

  @override
  String get archivedExercises => 'Archived';

  @override
  String createExercise(String name) {
    return 'Create \"$name\"';
  }

  @override
  String get newExercise => 'New exercise';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get nameEnglish => 'Name in English';

  @override
  String get nameSerbian => 'Name in Serbian';

  @override
  String get otherNameOptional =>
      'Optional. Without it, the other name is used.';

  @override
  String get nameNeeded => 'Enter a name.';

  @override
  String get muscleGroup => 'Muscle group';

  @override
  String get measuredIn => 'Measured in';

  @override
  String get kindLocked => 'Can\'t be changed once the exercise is used.';

  @override
  String get usualTraining => 'Usual training type';

  @override
  String get weightStep => 'Weight step (kg)';

  @override
  String get weightStepBad => 'Enter a number above 0.';

  @override
  String get note => 'Note';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Bring back';

  @override
  String get set => 'Set';

  @override
  String get repsShort => 'reps';

  @override
  String get lastTime => 'Last time';

  @override
  String lastTimeOther(String type) {
    return 'Last ($type)';
  }

  @override
  String setOf(int number, int all) {
    return 'Set $number of $all';
  }

  @override
  String get warmup => 'Warm-up';

  @override
  String get warmupShort => 'W';

  @override
  String warmupToggle(int number) {
    return 'Set $number, tap to switch warm-up';
  }

  @override
  String setDone(int number) {
    return 'Set $number done';
  }

  @override
  String get logSet => 'Log set';

  @override
  String less(String what) {
    return 'Less $what';
  }

  @override
  String moreOf(String what) {
    return 'More $what';
  }

  @override
  String get closePad => 'Close number pad';

  @override
  String get deleteDigit => 'Delete digit';

  @override
  String get addSet => '+ Set';

  @override
  String get skip => 'Skip';

  @override
  String get swap => 'Swap';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String deleteSet(int number) {
    return 'Delete set $number';
  }

  @override
  String get setDeleted => 'Set deleted';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String get emptyWorkoutTitle => 'What are you training?';

  @override
  String get emptyWorkoutBody => 'Add your first exercise.';

  @override
  String get finish => 'Finish';

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String finishTitle(String name) {
    return '$name done';
  }

  @override
  String get nothingLogged => 'No sets logged yet';

  @override
  String get nothingLoggedBody =>
      'You can keep training or discard this workout.';

  @override
  String openSetsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open sets won\'t be saved',
      one: '$count open set won\'t be saved',
    );
    return '$_temp0';
  }

  @override
  String get duration => 'duration';

  @override
  String get setsLabel => 'sets';

  @override
  String get volume => 'volume';

  @override
  String get howItFelt => 'How it felt (optional)';

  @override
  String get feelingLow => 'Hard';

  @override
  String get feelingHigh => 'Great';

  @override
  String get description => 'Description (optional)';

  @override
  String get descriptionHint => 'Slept badly, but bench felt strong';

  @override
  String get saveWorkout => 'Save workout';

  @override
  String get keepTraining => 'Keep training';

  @override
  String get discardWorkout => 'Discard workout';

  @override
  String get discardTitle => 'Discard this workout?';

  @override
  String get discardBody => 'Its logged sets will be deleted.';

  @override
  String get updateRoutine => 'Save today\'s changes to the routine';

  @override
  String get newRecord => 'New record';

  @override
  String recordOneRepMax(String kg, String previous) {
    return '$kg kg estimated 1RM (was $previous)';
  }

  @override
  String recordReps(String reps) {
    return '$reps reps';
  }

  @override
  String recordRepsAdded(String reps, String kg) {
    return '$reps reps with +$kg kg';
  }

  @override
  String recordTime(String time, String previous) {
    return '$time (was $previous)';
  }

  @override
  String get noHistoryTitle => 'No workouts yet';

  @override
  String get noHistoryBody => 'Finished workouts show up here.';

  @override
  String get noWorkoutsMonth => 'No workouts this month';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get repeatWorkout => 'Do it again';

  @override
  String get editWorkout => 'Edit';

  @override
  String get deleteWorkout => 'Delete workout';

  @override
  String get workoutDeleted => 'Workout deleted';

  @override
  String get finishCurrentFirst => 'Finish the workout in progress first.';

  @override
  String feltLabel(int value) {
    return 'Felt $value of 5';
  }

  @override
  String get repRanges => 'Suggested reps';

  @override
  String get repRangesBody =>
      'Shown during a workout and used to fill in new exercises.';

  @override
  String get noUpperLimit => 'No upper limit';

  @override
  String get sync => 'Backup';

  @override
  String get syncOk => 'Everything is backed up to your Google Sheet.';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are waiting to be backed up.',
      one: '$count change is waiting to be backed up.',
    );
    return '$_temp0';
  }

  @override
  String get syncSafe => 'Your data is safe on this device.';

  @override
  String get syncRunning => 'Backing up…';

  @override
  String syncLast(String time) {
    return 'Last backup: $time';
  }

  @override
  String get syncUnreachable =>
      'Google can\'t be reached. TrainWise will try again by itself.';

  @override
  String get syncSignIn => 'Google needs you to sign in again.';

  @override
  String get syncMissing =>
      'Your TrainWise sheet was deleted or is in the trash. You can restore it in Drive, or create a new one from the data on this device.';

  @override
  String get syncIncompatible =>
      'Your sheet doesn\'t match this version of the app. Update the app.';

  @override
  String get syncNow => 'Back up now';

  @override
  String get syncReconnect => 'Sign in again';

  @override
  String get syncNewSheet => 'Create a new sheet';

  @override
  String syncWrongAccount(String email) {
    return 'That is a different Google account. Sign in with $email.';
  }

  @override
  String get close => 'Close';

  @override
  String get loginRestoring => 'Getting your data from the sheet…';

  @override
  String signOutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes aren\'t in your Google Sheet yet and will be lost.',
      one: '$count change isn\'t in your Google Sheet yet and will be lost.',
    );
    return '$_temp0';
  }
}
