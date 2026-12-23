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
  String exercisePictureOf(String name) {
    return 'Picture of $name';
  }

  @override
  String pictureCredit(String author, String license) {
    return 'Picture: $author, $license, via wger.de. Resized.';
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

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This week';

  @override
  String workoutsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '$count workout',
    );
    return '$_temp0';
  }

  @override
  String workoutsOf(int done, int target) {
    return '$done of $target workouts';
  }

  @override
  String weekStreak(int count) {
    return '$count-week streak';
  }

  @override
  String nextUp(String name) {
    return 'Next: $name';
  }

  @override
  String get strength => 'Strength';

  @override
  String get overallStrength => 'Overall strength';

  @override
  String sinceDate(String date) {
    return 'since $date';
  }

  @override
  String get allExercisesEstimated => 'All exercises, estimated';

  @override
  String get strengthSoon => 'Shows up after two weeks of training.';

  @override
  String get bodyWeight => 'Weight';

  @override
  String get logWeight => 'Add weight';

  @override
  String get weightShort => '+ Weight';

  @override
  String get sevenDayAverage => '7-day average';

  @override
  String get average => 'average';

  @override
  String get noWeightTitle => 'Add your first weight';

  @override
  String get noWeightBody =>
      'The 7-day average smooths out daily ups and downs.';

  @override
  String get nothingInRange => 'Nothing in this period';

  @override
  String inPeriod(String change) {
    return '$change in this period';
  }

  @override
  String valueBetween(String min, String max) {
    return 'Enter a value from $min to $max.';
  }

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get moreMeasurements => 'More measurements';

  @override
  String get moreMeasurementsBody => 'Smart-scale values and body sizes';

  @override
  String get addMeasurements => 'Add measurements';

  @override
  String get fillWhatYouHave => 'Fill in only what you measured.';

  @override
  String get bodyFat => 'Body fat';

  @override
  String get fatMass => 'Fat mass';

  @override
  String get muscleMass => 'Skeletal muscle';

  @override
  String get bodyWater => 'Body water';

  @override
  String get metabolism => 'Basal metabolic rate';

  @override
  String get waist => 'Waist';

  @override
  String get arm => 'Arm';

  @override
  String get thigh => 'Thigh';

  @override
  String get height => 'Height';

  @override
  String get bmiFromHeight => 'BMI, from height and weight';

  @override
  String get newGoal => 'New goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get goalDeleted => 'Goal deleted';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get noGoalsTitle => 'Set your first goal';

  @override
  String get noGoalsBody => 'A lift, a body weight or workouts a week.';

  @override
  String get goalLift => 'Lift';

  @override
  String get goalWeekly => 'Weekly';

  @override
  String goalWeight(String kg) {
    return 'Weight $kg kg';
  }

  @override
  String goalWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts a week',
      one: '$count workout a week',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Reached';

  @override
  String nowKg(String kg) {
    return '$kg kg now';
  }

  @override
  String repsOf(String done, String target) {
    return '$done of $target reps';
  }

  @override
  String countOf(String done, String target) {
    return '$done of $target';
  }

  @override
  String oneRepMaxOf(String now, String target) {
    return 'Estimated 1RM $now of $target kg';
  }

  @override
  String get noSetsYet => 'No sets logged for this yet';

  @override
  String projection(String date) {
    return 'Projection at this pace: $date';
  }

  @override
  String targetDay(String date) {
    return 'Target date: $date';
  }

  @override
  String get targetDateOptional => 'Target date (optional)';

  @override
  String get clearDate => 'Clear date';

  @override
  String get chooseExercise => 'Choose an exercise';

  @override
  String get noTimeGoals =>
      'Timed exercises can\'t have a goal yet. Choose another one.';

  @override
  String get anyType => 'Any';

  @override
  String get goalTypeHelp =>
      'Strength and Any compare estimated 1RM. Other types, and bodyweight exercises, count the most reps at this kg or more.';

  @override
  String get targetWeight => 'Target weight (kg)';

  @override
  String get currentWeight => 'Weight now (kg)';

  @override
  String get workoutsPerWeek => 'Workouts a week';

  @override
  String get kgField => 'Weight (kg)';

  @override
  String get addedKgField => 'Added kg (0 for none)';

  @override
  String get repsField => 'Reps';

  @override
  String get noChartsTitle => 'No charts yet';

  @override
  String get noChartsBody => 'They fill in as you finish workouts.';

  @override
  String rangeMonths(int count) {
    return '${count}M';
  }

  @override
  String get rangeYear => '1Y';

  @override
  String get rangeAll => 'All';

  @override
  String get allExercises => 'All exercises';

  @override
  String get allTypes => 'All types';

  @override
  String get exercisesBehind => 'See each exercise';

  @override
  String get strengthHow =>
      'Average change in estimated 1RM of your exercises, week by week.';

  @override
  String get enduranceNoStrength =>
      'Endurance sets don\'t count toward estimated strength.';

  @override
  String get estimatedMax => 'Estimated 1RM, best set of the day';

  @override
  String get mostReps => 'Most reps in a set';

  @override
  String get longestSet => 'Longest set';

  @override
  String get perWeek => 'Per week';

  @override
  String get workoutsMetric => 'Workouts';

  @override
  String get repsMetric => 'Reps';

  @override
  String get volumeMetric => 'Volume (kg × reps)';

  @override
  String get averageKg => 'Average kg';

  @override
  String get trendNote => 'Dashed line: trend without the current week';

  @override
  String get typeShare => 'Working sets by training type';

  @override
  String get muscleSets => 'Sets per muscle group, weekly average';

  @override
  String get exerciseChanges => 'Change by exercise';

  @override
  String chartSummary(String first, String last) {
    return 'Chart: $first to $last';
  }

  @override
  String oneRepMaxChange(String first, String last) {
    return '1RM $first kg, now $last kg';
  }

  @override
  String get trainingTypeLabel => 'Training type';

  @override
  String get protein => 'Protein';

  @override
  String get kcal => 'Kcal';

  @override
  String get carbs => 'Carbs';

  @override
  String get fat => 'Fat';

  @override
  String proteinAmount(String g) {
    return '$g g protein';
  }

  @override
  String kcalAmount(String value) {
    return '$value kcal';
  }

  @override
  String carbsAmount(String g) {
    return '$g g carbs';
  }

  @override
  String fatAmount(String g) {
    return '$g g fat';
  }

  @override
  String get setTarget => 'Set target';

  @override
  String ofTarget(String value) {
    return 'of $value';
  }

  @override
  String nearTarget(String value) {
    return 'near $value';
  }

  @override
  String get showMacros => 'Show carbs and fat';

  @override
  String get stateRaw => 'raw';

  @override
  String get stateCooked => 'cooked';

  @override
  String get stateReady => 'ready to eat';

  @override
  String get pieceShort => 'pcs';

  @override
  String get unitGrams => 'Grams';

  @override
  String get unitMl => 'ml';

  @override
  String get unitPieces => 'Pieces';

  @override
  String get addFood => 'Add food';

  @override
  String get chooseFood => 'Choose a food';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get nameOptional => 'Name (optional)';

  @override
  String get enterProteinOrKcal => 'Enter protein, kcal or both.';

  @override
  String get proteinImplausible =>
      'Check the numbers: this much protein has more kcal than that.';

  @override
  String get proteinTooHigh =>
      'Over 500 g of protein in a day. Check the entries.';

  @override
  String get tapToLog => 'Tap to add';

  @override
  String get holdForAmount => 'Hold for another amount';

  @override
  String get otherAmount => 'Another amount';

  @override
  String logged(String name) {
    return 'Added: $name';
  }

  @override
  String get eaten => 'Eaten';

  @override
  String get nothingEaten => 'Nothing logged for this day';

  @override
  String copyDay(String date) {
    return 'Copy from $date';
  }

  @override
  String get dayCopied => 'Day copied';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get foodAverages => 'Protein and kcal over time';

  @override
  String get averageNote =>
      'Only logged days count. Today is left out until it is over. The line is the 7-day average.';

  @override
  String averageOfDays(int logged, int all) {
    return 'average of logged days ($logged of $all)';
  }

  @override
  String averageLogged(String value, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days logged',
      one: '$count day logged',
    );
    return 'Last 7 days: $value on average, $_temp0';
  }

  @override
  String todayAmount(String value) {
    return '$value today';
  }

  @override
  String goalProtein(String g) {
    return 'Protein $g g a day';
  }

  @override
  String goalKcal(String value) {
    return '$value kcal a day';
  }

  @override
  String get proteinTarget => 'Protein a day (g)';

  @override
  String get kcalTarget => 'Kcal a day';

  @override
  String get kcalTargetHelp => 'A number to land near: within 10% counts.';

  @override
  String get myFoods => 'My foods and meals';

  @override
  String get builtInFoods => 'From the list';

  @override
  String get categoryAll => 'All';

  @override
  String searchInCategory(String category) {
    return 'Search in $category';
  }

  @override
  String get searchInAll => 'Search in all';

  @override
  String get foodMeals => 'My meals';

  @override
  String get foodMeat => 'Meat';

  @override
  String get foodFish => 'Fish';

  @override
  String get foodEggsDairy => 'Eggs and dairy';

  @override
  String get foodGrains => 'Grains';

  @override
  String get foodVegetables => 'Vegetables';

  @override
  String get foodFruit => 'Fruit';

  @override
  String get foodLegumesNuts => 'Legumes and nuts';

  @override
  String get foodOther => 'Other';

  @override
  String get archivedFoods => 'Archived';

  @override
  String get newFood => 'New food';

  @override
  String get editFood => 'Edit food';

  @override
  String get foodName => 'Name';

  @override
  String get valuesPer => 'Values below are for';

  @override
  String get usualPortion => 'Usual portion';

  @override
  String get pieceWeight => 'One piece';

  @override
  String get pastDaysStay =>
      'Changes apply from now on. Logged days keep their numbers.';

  @override
  String get meal => 'Meal';

  @override
  String get newMeal => 'New meal';

  @override
  String get newMealBody => 'Several foods, added with one tap';

  @override
  String get editMeal => 'Edit meal';

  @override
  String get deleteMeal => 'Delete meal';

  @override
  String get mealDeleted => 'Meal deleted';

  @override
  String get mealName => 'Meal name';

  @override
  String get mealEmpty => 'Add at least one food.';

  @override
  String get foodSource =>
      'Values of the listed foods: U.S. Department of Agriculture, Agricultural Research Service, FoodData Central.';

  @override
  String get getStarted => 'First steps';

  @override
  String get introTarget => 'Set a protein or kcal target';

  @override
  String get introInstall => 'Put TrainWise on your home screen';

  @override
  String get introInstallBody =>
      'Open the browser menu and choose “Add to Home screen” or “Install app”. TrainWise then opens like any other app, and the browser is less likely to delete its data.';

  @override
  String get readyRoutines => 'Ready routines';

  @override
  String get readyRoutinesBody =>
      'Pick one to start from. You can change everything in it.';

  @override
  String get showTour => 'Show intro';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Get started';

  @override
  String tourPage(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get tourTrainTitle => 'Train fast';

  @override
  String get tourTrainBody =>
      'Build routines, log each set in a few taps with the number pad, and let the rest timer count for you.';

  @override
  String get tourExercisesTitle => 'Exercises';

  @override
  String get tourExercisesBody =>
      'A library with pictures for every move, and your own exercises when something is missing.';

  @override
  String get tourFoodTitle => 'Food';

  @override
  String get tourFoodBody =>
      'Built-in foods, your own meals and quick add. Protein and kcal rings show how far you are today.';

  @override
  String get tourBodyTitle => 'Body and goals';

  @override
  String get tourBodyBody =>
      'Log weight and measurements, set goals and see a forecast of when you will reach them.';

  @override
  String get tourProgressTitle => 'Progress and backup';

  @override
  String get tourProgressBody =>
      'Charts and a strength trend. Everything is saved on this device first, works offline and is backed up to a Google Sheet in your Drive.';
}
