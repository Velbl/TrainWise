// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get navTrain => 'Trening';

  @override
  String get navFood => 'Hrana';

  @override
  String get navHome => 'Početna';

  @override
  String get navBody => 'Telo';

  @override
  String get navProgress => 'Napredak';

  @override
  String get segWorkout => 'Trening';

  @override
  String get segHistory => 'Istorija';

  @override
  String get segGoals => 'Ciljevi';

  @override
  String get segCharts => 'Grafikoni';

  @override
  String get loginTaglineA => 'Prati trening. ';

  @override
  String get loginTaglineB => 'Mudro.';

  @override
  String get loginContinueGoogle => 'Nastavi sa Google nalogom';

  @override
  String get loginSigningIn => 'Prijavljivanje…';

  @override
  String get loginPreparingSheet => 'Tražim ili pravim tvoju TrainWise tabelu…';

  @override
  String get loginNote =>
      'TrainWise čuva podatke na ovom uređaju, a rezervnu kopiju u Google tabeli na tvom Drive-u. Ne vidi tvoje druge fajlove.';

  @override
  String get loginCancelled => 'Prijava je zatvorena pre kraja.';

  @override
  String get loginFailed =>
      'Prijava nije uspela. Proveri vezu i pokušaj ponovo.';

  @override
  String get loginSheetFailed =>
      'Tvoja TrainWise tabela nije mogla da se proveri, pa ništa nije napravljeno. Pokušaj ponovo.';

  @override
  String get loginSheetIncompatible =>
      'Tvoja TrainWise tabela ne odgovara ovoj verziji aplikacije. Ažuriraj aplikaciju i pokušaj ponovo.';

  @override
  String get storageNone =>
      'Ovaj pregledač ne može da čuva podatke, na primer u privatnom prozoru. Otvori TrainWise u običnom Chrome prozoru.';

  @override
  String get startFailedTitle => 'Podaci nisu mogli da se otvore';

  @override
  String get startFailedBody =>
      'Ništa nije obrisano. Potpuno zatvori TrainWise i otvori ga ponovo.';

  @override
  String get settings => 'Podešavanja';

  @override
  String get settingsLanguage => 'Jezik';

  @override
  String get settingsSignOut => 'Odjavi se';

  @override
  String get deviceCheck => 'Provera uređaja';

  @override
  String get signOutTitle => 'Odjava?';

  @override
  String get signOutBody =>
      'Podaci na ovom uređaju biće uklonjeni. Google tabela ostaje na tvom Drive-u.';

  @override
  String get cancel => 'Otkaži';

  @override
  String get checkIntro =>
      'Sačuvaj probni zapis, potpuno zatvori aplikaciju, uključi avionski režim i otvori je ponovo. Zapis mora i dalje da bude ovde.';

  @override
  String get checkSave => 'Sačuvaj probni zapis';

  @override
  String get checkSaveFailed => 'Probni zapis nije sačuvan.';

  @override
  String checkRecords(int count) {
    return 'Sačuvano probnih zapisa: $count';
  }

  @override
  String checkLast(String time) {
    return 'Poslednji put: $time';
  }

  @override
  String checkDuration(int ms) {
    return 'Čuvanje je trajalo $ms ms';
  }

  @override
  String checkStorage(String kind) {
    return 'Skladište: $kind';
  }

  @override
  String checkProtected(String value) {
    return 'Zaštićeno od automatskog brisanja: $value';
  }

  @override
  String checkVersion(String version) {
    return 'Verzija: $version';
  }

  @override
  String get yes => 'da';

  @override
  String get no => 'ne';

  @override
  String get typeStrength => 'Snaga';

  @override
  String get typeHypertrophy => 'Hipertrofija';

  @override
  String get typeEndurance => 'Izdržljivost';

  @override
  String get muscleChest => 'Grudi';

  @override
  String get muscleBack => 'Leđa';

  @override
  String get muscleShoulders => 'Ramena';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Podlaktice';

  @override
  String get muscleQuads => 'Prednja loža';

  @override
  String get muscleHamstrings => 'Zadnja loža';

  @override
  String get muscleGlutes => 'Gluteus';

  @override
  String get muscleCalves => 'Listovi';

  @override
  String get muscleCore => 'Trbuh i trup';

  @override
  String get muscleFullBody => 'Celo telo';

  @override
  String get kindWeightReps => 'Kilaža × ponavljanja';

  @override
  String get kindBodyweight => 'Telesna težina';

  @override
  String get kindTime => 'Vreme';

  @override
  String get save => 'Sačuvaj';

  @override
  String get done => 'Gotovo';

  @override
  String get add => 'Dodaj';

  @override
  String get delete => 'Obriši';

  @override
  String get undo => 'Vrati';

  @override
  String get more => 'Više';

  @override
  String get notSaved => 'Ovo nije sačuvano. Pokušaj ponovo.';

  @override
  String get bodyweightShort => 'TT';

  @override
  String get kg => 'kg';

  @override
  String get addedKg => 'dodatih kg';

  @override
  String get reps => 'ponavljanja';

  @override
  String get seconds => 'sekundi';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serija',
      few: '$count serije',
      one: '$count serija',
    );
    return '$_temp0';
  }

  @override
  String setsProgress(int done, int all) {
    return '$done od $all serija';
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
  String get startEmpty => 'Prazan trening';

  @override
  String get start => 'Počni';

  @override
  String get resumeWorkout => 'Nastavi trening';

  @override
  String get workout => 'Trening';

  @override
  String get routines => 'Rutine';

  @override
  String get newRoutine => 'Nova rutina';

  @override
  String get routineName => 'Naziv rutine';

  @override
  String get routineNameHint => 'Gornji deo, noge, ponedeljak…';

  @override
  String get noRoutinesTitle => 'Napravi prvu rutinu';

  @override
  String get noRoutinesBody =>
      'Rutina je spisak vežbi. Kad je pokreneš, već su upisane kilaže od prošlog puta.';

  @override
  String get routineEmpty => 'Još nema vežbi';

  @override
  String lastDone(String date) {
    return 'Poslednji put $date';
  }

  @override
  String get neverDone => 'Još nije rađena';

  @override
  String get editRoutine => 'Izmeni rutinu';

  @override
  String get renameRoutine => 'Preimenuj';

  @override
  String get archiveRoutine => 'Ukloni rutinu';

  @override
  String get routineArchived => 'Rutina je uklonjena. Prošli treninzi ostaju.';

  @override
  String get exerciseRemoved => 'Vežba je uklonjena';

  @override
  String get targetSets => 'Serije';

  @override
  String get repsFrom => 'Ponavljanja od';

  @override
  String get repsTo => 'do';

  @override
  String suggestedReps(String range) {
    return 'Predlog: $range ponavljanja';
  }

  @override
  String get useSuggested => 'Koristi predložena';

  @override
  String get customReps => 'Zadaj svoja ponavljanja';

  @override
  String get exercises => 'Vežbe';

  @override
  String get addExercise => 'Dodaj vežbu';

  @override
  String get searchExercises => 'Traži na srpskom ili engleskom';

  @override
  String get myExercises => 'Moje vežbe';

  @override
  String get builtInExercises => 'Sa spiska';

  @override
  String get archivedExercises => 'Arhivirane';

  @override
  String createExercise(String name) {
    return 'Napravi „$name“';
  }

  @override
  String exercisePictureOf(String name) {
    return 'Slika vežbe „$name“';
  }

  @override
  String pictureCredit(String author, String license) {
    return 'Slika: $author, $license, preko wger.de. Smanjena.';
  }

  @override
  String get newExercise => 'Nova vežba';

  @override
  String get editExercise => 'Izmeni vežbu';

  @override
  String get nameEnglish => 'Naziv na engleskom';

  @override
  String get nameSerbian => 'Naziv na srpskom';

  @override
  String get otherNameOptional =>
      'Nije obavezno. Bez njega se koristi drugi naziv.';

  @override
  String get nameNeeded => 'Upiši naziv.';

  @override
  String get muscleGroup => 'Mišićna grupa';

  @override
  String get measuredIn => 'Meri se u';

  @override
  String get kindLocked => 'Ne može da se menja kad je vežba već korišćena.';

  @override
  String get usualTraining => 'Uobičajen tip treninga';

  @override
  String get weightStep => 'Korak kilaže (kg)';

  @override
  String get weightStepBad => 'Upiši broj veći od 0.';

  @override
  String get note => 'Beleška';

  @override
  String get archive => 'Arhiviraj';

  @override
  String get unarchive => 'Vrati iz arhive';

  @override
  String get set => 'Serija';

  @override
  String get repsShort => 'pon.';

  @override
  String get lastTime => 'Prošli put';

  @override
  String lastTimeOther(String type) {
    return 'Prošli ($type)';
  }

  @override
  String setOf(int number, int all) {
    return 'Serija $number od $all';
  }

  @override
  String get warmup => 'Zagrevanje';

  @override
  String get warmupShort => 'Z';

  @override
  String warmupToggle(int number) {
    return 'Serija $number, dodirni za zagrevanje';
  }

  @override
  String setDone(int number) {
    return 'Serija $number gotova';
  }

  @override
  String get logSet => 'Upiši seriju';

  @override
  String less(String what) {
    return 'Manje: $what';
  }

  @override
  String moreOf(String what) {
    return 'Više: $what';
  }

  @override
  String get closePad => 'Zatvori tastaturu';

  @override
  String get deleteDigit => 'Obriši cifru';

  @override
  String get addSet => '+ Serija';

  @override
  String get skip => 'Preskoči';

  @override
  String get swap => 'Zameni';

  @override
  String get moveUp => 'Pomeri gore';

  @override
  String get moveDown => 'Pomeri dole';

  @override
  String deleteSet(int number) {
    return 'Obriši seriju $number';
  }

  @override
  String get setDeleted => 'Serija je obrisana';

  @override
  String get removeExercise => 'Ukloni vežbu';

  @override
  String get emptyWorkoutTitle => 'Šta treniraš?';

  @override
  String get emptyWorkoutBody => 'Dodaj prvu vežbu.';

  @override
  String get finish => 'Završi';

  @override
  String get finishWorkout => 'Završi trening';

  @override
  String finishTitle(String name) {
    return '$name: gotovo';
  }

  @override
  String get nothingLogged => 'Još nema upisanih serija';

  @override
  String get nothingLoggedBody =>
      'Možeš da nastaviš ili da odbaciš ovaj trening.';

  @override
  String openSetsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neurađenih serija se ne čuva',
      few: '$count neurađene serije se ne čuvaju',
      one: '$count neurađena serija se ne čuva',
    );
    return '$_temp0';
  }

  @override
  String get duration => 'trajanje';

  @override
  String get setsLabel => 'serije';

  @override
  String get volume => 'obim';

  @override
  String get howItFelt => 'Kakav je osećaj (opciono)';

  @override
  String get feelingLow => 'Teško';

  @override
  String get feelingHigh => 'Odlično';

  @override
  String get description => 'Opis (opciono)';

  @override
  String get descriptionHint => 'Malo sna, ali je benč išao dobro';

  @override
  String get saveWorkout => 'Sačuvaj trening';

  @override
  String get keepTraining => 'Nastavi trening';

  @override
  String get discardWorkout => 'Odbaci trening';

  @override
  String get discardTitle => 'Odbaciti ovaj trening?';

  @override
  String get discardBody => 'Upisane serije biće obrisane.';

  @override
  String get updateRoutine => 'Sačuvaj današnje izmene u rutinu';

  @override
  String get newRecord => 'Novi rekord';

  @override
  String recordOneRepMax(String kg, String previous) {
    return '$kg kg procenjeni 1RM (bilo $previous)';
  }

  @override
  String recordReps(String reps) {
    return 'Ponavljanja: $reps';
  }

  @override
  String recordRepsAdded(String reps, String kg) {
    return 'Ponavljanja: $reps sa +$kg kg';
  }

  @override
  String recordTime(String time, String previous) {
    return '$time (bilo $previous)';
  }

  @override
  String get noHistoryTitle => 'Još nema treninga';

  @override
  String get noHistoryBody => 'Ovde se pojavljuju završeni treninzi.';

  @override
  String get noWorkoutsMonth => 'Nema treninga ovog meseca';

  @override
  String get previousMonth => 'Prethodni mesec';

  @override
  String get nextMonth => 'Sledeći mesec';

  @override
  String get repeatWorkout => 'Uradi ponovo';

  @override
  String get editWorkout => 'Izmeni';

  @override
  String get deleteWorkout => 'Obriši trening';

  @override
  String get workoutDeleted => 'Trening je obrisan';

  @override
  String get finishCurrentFirst => 'Prvo završi trening koji je u toku.';

  @override
  String feltLabel(int value) {
    return 'Osećaj $value od 5';
  }

  @override
  String get repRanges => 'Predložena ponavljanja';

  @override
  String get repRangesBody =>
      'Vide se tokom treninga i upisuju se kod novih vežbi.';

  @override
  String get noUpperLimit => 'Bez gornje granice';

  @override
  String get sync => 'Rezervna kopija';

  @override
  String get syncOk => 'Sve je sačuvano u tvojoj Google tabeli.';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count izmena čeka na čuvanje u tabeli.',
      few: '$count izmene čekaju na čuvanje u tabeli.',
      one: '$count izmena čeka na čuvanje u tabeli.',
    );
    return '$_temp0';
  }

  @override
  String get syncSafe => 'Podaci su bezbedni na ovom uređaju.';

  @override
  String get syncRunning => 'Čuvam u tabelu…';

  @override
  String syncLast(String time) {
    return 'Poslednja kopija: $time';
  }

  @override
  String get syncUnreachable =>
      'Google nije dostupan. TrainWise će sam pokušati ponovo.';

  @override
  String get syncSignIn => 'Potrebno je da se ponovo prijaviš na Google.';

  @override
  String get syncMissing =>
      'Tvoja TrainWise tabela je obrisana ili je u otpadu. Možeš da je vratiš na Drive-u ili da napraviš novu od podataka sa ovog uređaja.';

  @override
  String get syncIncompatible =>
      'Tabela ne odgovara ovoj verziji aplikacije. Ažuriraj aplikaciju.';

  @override
  String get syncNow => 'Sačuvaj sada';

  @override
  String get syncReconnect => 'Prijavi se ponovo';

  @override
  String get syncNewSheet => 'Napravi novu tabelu';

  @override
  String syncWrongAccount(String email) {
    return 'To je drugi Google nalog. Prijavi se kao $email.';
  }

  @override
  String get close => 'Zatvori';

  @override
  String get loginRestoring => 'Preuzimam tvoje podatke iz tabele…';

  @override
  String signOutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count izmena još nije u Google tabeli i biće izgubljena.',
      few: '$count izmene još nisu u Google tabeli i biće izgubljene.',
      one: '$count izmena još nije u Google tabeli i biće izgubljena.',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Danas';

  @override
  String get thisWeek => 'Ova nedelja';

  @override
  String workoutsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treninga',
      few: '$count treninga',
      one: '$count trening',
    );
    return '$_temp0';
  }

  @override
  String workoutsOf(int done, int target) {
    return '$done od $target treninga';
  }

  @override
  String weekStreak(int count) {
    return 'Niz nedelja: $count';
  }

  @override
  String nextUp(String name) {
    return 'Sledeće: $name';
  }

  @override
  String get strength => 'Snaga';

  @override
  String get overallStrength => 'Ukupna snaga';

  @override
  String sinceDate(String date) {
    return 'od $date';
  }

  @override
  String get allExercisesEstimated => 'Sve vežbe, procena';

  @override
  String get strengthSoon => 'Pojavljuje se posle dve nedelje treninga.';

  @override
  String get bodyWeight => 'Težina';

  @override
  String get logWeight => 'Dodaj težinu';

  @override
  String get weightShort => '+ Težina';

  @override
  String get sevenDayAverage => 'Prosek 7 dana';

  @override
  String get average => 'prosek';

  @override
  String get noWeightTitle => 'Dodaj prvu težinu';

  @override
  String get noWeightBody => 'Prosek 7 dana ublažava dnevne oscilacije.';

  @override
  String get nothingInRange => 'Nema podataka za ovaj period';

  @override
  String inPeriod(String change) {
    return '$change u ovom periodu';
  }

  @override
  String valueBetween(String min, String max) {
    return 'Unesi vrednost od $min do $max.';
  }

  @override
  String get entryDeleted => 'Unos je obrisan';

  @override
  String get moreMeasurements => 'Još merenja';

  @override
  String get moreMeasurementsBody => 'Vrednosti sa pametne vage i obimi';

  @override
  String get addMeasurements => 'Dodaj merenja';

  @override
  String get fillWhatYouHave => 'Popuni samo ono što je izmereno.';

  @override
  String get bodyFat => 'Telesna mast';

  @override
  String get fatMass => 'Masa masti';

  @override
  String get muscleMass => 'Skeletni mišići';

  @override
  String get bodyWater => 'Voda u telu';

  @override
  String get metabolism => 'Bazalni metabolizam';

  @override
  String get waist => 'Struk';

  @override
  String get arm => 'Ruka';

  @override
  String get thigh => 'Butina';

  @override
  String get height => 'Visina';

  @override
  String get bmiFromHeight => 'BMI, iz visine i težine';

  @override
  String get newGoal => 'Novi cilj';

  @override
  String get editGoal => 'Izmeni cilj';

  @override
  String get goalDeleted => 'Cilj je obrisan';

  @override
  String get deleteGoal => 'Obriši cilj';

  @override
  String get noGoalsTitle => 'Postavi prvi cilj';

  @override
  String get noGoalsBody =>
      'Kilaža na vežbi, telesna težina ili broj treninga nedeljno.';

  @override
  String get goalLift => 'Vežba';

  @override
  String get goalWeekly => 'Nedeljno';

  @override
  String goalWeight(String kg) {
    return 'Težina $kg kg';
  }

  @override
  String goalWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treninga nedeljno',
      few: '$count treninga nedeljno',
      one: '$count trening nedeljno',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Ostvareno';

  @override
  String nowKg(String kg) {
    return 'sada $kg kg';
  }

  @override
  String repsOf(String done, String target) {
    return '$done od $target pon.';
  }

  @override
  String countOf(String done, String target) {
    return '$done od $target';
  }

  @override
  String oneRepMaxOf(String now, String target) {
    return 'Procenjeni 1RM $now od $target kg';
  }

  @override
  String get noSetsYet => 'Još nema serija za ovaj cilj';

  @override
  String projection(String date) {
    return 'Projekcija ovim tempom: $date';
  }

  @override
  String targetDay(String date) {
    return 'Ciljni datum: $date';
  }

  @override
  String get targetDateOptional => 'Ciljni datum (opciono)';

  @override
  String get clearDate => 'Ukloni datum';

  @override
  String get chooseExercise => 'Izaberi vežbu';

  @override
  String get noTimeGoals =>
      'Vežbe na vreme još ne mogu imati cilj. Izaberi drugu.';

  @override
  String get anyType => 'Bilo koji';

  @override
  String get goalTypeHelp =>
      'Snaga i Bilo koji porede procenjeni 1RM. Ostali tipovi i vežbe sa sopstvenom težinom broje najviše ponavljanja sa ovom ili većom kilažom.';

  @override
  String get targetWeight => 'Ciljna težina (kg)';

  @override
  String get currentWeight => 'Težina sada (kg)';

  @override
  String get workoutsPerWeek => 'Treninga nedeljno';

  @override
  String get kgField => 'Kilaža (kg)';

  @override
  String get addedKgField => 'Dodato kg (0 ako nema)';

  @override
  String get repsField => 'Ponavljanja';

  @override
  String get noChartsTitle => 'Još nema grafikona';

  @override
  String get noChartsBody => 'Popunjavaju se kako završavaš treninge.';

  @override
  String rangeMonths(int count) {
    return '${count}M';
  }

  @override
  String get rangeYear => '1G';

  @override
  String get rangeAll => 'Sve';

  @override
  String get allExercises => 'Sve vežbe';

  @override
  String get allTypes => 'Svi tipovi';

  @override
  String get exercisesBehind => 'Pogledaj po vežbama';

  @override
  String get strengthHow =>
      'Prosečna promena procenjenog 1RM tvojih vežbi, iz nedelje u nedelju.';

  @override
  String get enduranceNoStrength =>
      'Serije izdržljivosti se ne računaju u procenjenu snagu.';

  @override
  String get estimatedMax => 'Procenjeni 1RM, najbolja serija dana';

  @override
  String get mostReps => 'Najviše ponavljanja u seriji';

  @override
  String get longestSet => 'Najduža serija';

  @override
  String get perWeek => 'Nedeljno';

  @override
  String get workoutsMetric => 'Treninzi';

  @override
  String get repsMetric => 'Ponavljanja';

  @override
  String get volumeMetric => 'Obim (kg × pon.)';

  @override
  String get averageKg => 'Prosečna kilaža';

  @override
  String get trendNote => 'Isprekidana linija: trend bez tekuće nedelje';

  @override
  String get typeShare => 'Radne serije po tipu treninga';

  @override
  String get muscleSets => 'Serije po mišićnoj grupi, nedeljni prosek';

  @override
  String get exerciseChanges => 'Promena po vežbama';

  @override
  String chartSummary(String first, String last) {
    return 'Grafikon: od $first do $last';
  }

  @override
  String oneRepMaxChange(String first, String last) {
    return '1RM $first kg, sada $last kg';
  }

  @override
  String get trainingTypeLabel => 'Tip treninga';

  @override
  String get protein => 'Proteini';

  @override
  String get kcal => 'Kcal';

  @override
  String get carbs => 'Ugljeni hidrati';

  @override
  String get fat => 'Masti';

  @override
  String proteinAmount(String g) {
    return '$g g proteina';
  }

  @override
  String kcalAmount(String value) {
    return '$value kcal';
  }

  @override
  String carbsAmount(String g) {
    return '$g g ugljenih hidrata';
  }

  @override
  String fatAmount(String g) {
    return '$g g masti';
  }

  @override
  String get setTarget => 'Postavi cilj';

  @override
  String ofTarget(String value) {
    return 'od $value';
  }

  @override
  String nearTarget(String value) {
    return 'oko $value';
  }

  @override
  String get showMacros => 'Prikaži ugljene hidrate i masti';

  @override
  String get stateRaw => 'sirovo';

  @override
  String get stateCooked => 'kuvano/pečeno';

  @override
  String get stateReady => 'spremno za jelo';

  @override
  String get pieceShort => 'kom.';

  @override
  String get unitGrams => 'Grami';

  @override
  String get unitMl => 'ml';

  @override
  String get unitPieces => 'Komadi';

  @override
  String get addFood => 'Dodaj hranu';

  @override
  String get chooseFood => 'Izaberi hranu';

  @override
  String get quickAdd => 'Brzi unos';

  @override
  String get editEntry => 'Izmeni unos';

  @override
  String get nameOptional => 'Naziv (opciono)';

  @override
  String get enterProteinOrKcal => 'Unesi proteine, kcal ili oboje.';

  @override
  String get proteinImplausible =>
      'Proveri brojeve: toliko proteina ima više kcal od toga.';

  @override
  String get proteinTooHigh => 'Preko 500 g proteina u danu. Proveri unose.';

  @override
  String get tapToLog => 'Dodirni za unos';

  @override
  String get holdForAmount => 'Drži za drugu količinu';

  @override
  String get otherAmount => 'Druga količina';

  @override
  String logged(String name) {
    return 'Dodato: $name';
  }

  @override
  String get eaten => 'Pojedeno';

  @override
  String get nothingEaten => 'Nema unosa za ovaj dan';

  @override
  String copyDay(String date) {
    return 'Kopiraj od $date';
  }

  @override
  String get dayCopied => 'Dan je kopiran';

  @override
  String get previousDay => 'Prethodni dan';

  @override
  String get nextDay => 'Sledeći dan';

  @override
  String get foodAverages => 'Proteini i kcal kroz vreme';

  @override
  String get averageNote =>
      'Računaju se samo dani sa unosima. Današnji dan se ne računa dok ne prođe. Linija je prosek 7 dana.';

  @override
  String averageOfDays(int logged, int all) {
    return 'prosek dana sa unosima ($logged od $all)';
  }

  @override
  String averageLogged(String value, int count) {
    return 'Poslednjih 7 dana: prosek $value, dana sa unosima: $count';
  }

  @override
  String todayAmount(String value) {
    return 'danas $value';
  }

  @override
  String goalProtein(String g) {
    return 'Proteini $g g dnevno';
  }

  @override
  String goalKcal(String value) {
    return '$value kcal dnevno';
  }

  @override
  String get proteinTarget => 'Proteini dnevno (g)';

  @override
  String get kcalTarget => 'Kcal dnevno';

  @override
  String get kcalTargetHelp =>
      'Broj kome se približavaš: važi i 10% više ili manje.';

  @override
  String get myFoods => 'Moja hrana i obroci';

  @override
  String get builtInFoods => 'Sa liste';

  @override
  String get categoryAll => 'Sve';

  @override
  String searchInCategory(String category) {
    return 'Traži: $category';
  }

  @override
  String get searchInAll => 'Traži u svemu';

  @override
  String get foodMeals => 'Moji obroci';

  @override
  String get foodMeat => 'Meso';

  @override
  String get foodFish => 'Riba';

  @override
  String get foodEggsDairy => 'Jaja i mlečno';

  @override
  String get foodGrains => 'Žitarice';

  @override
  String get foodVegetables => 'Povrće';

  @override
  String get foodFruit => 'Voće';

  @override
  String get foodLegumesNuts => 'Mahunarke i orašasto';

  @override
  String get foodOther => 'Ostalo';

  @override
  String get archivedFoods => 'Arhivirana hrana';

  @override
  String get newFood => 'Nova hrana';

  @override
  String get editFood => 'Izmeni hranu';

  @override
  String get foodName => 'Naziv';

  @override
  String get valuesPer => 'Vrednosti ispod su za';

  @override
  String get usualPortion => 'Uobičajena porcija';

  @override
  String get pieceWeight => 'Jedan komad';

  @override
  String get pastDaysStay =>
      'Izmene važe od sada. Uneti dani zadržavaju svoje brojeve.';

  @override
  String get meal => 'Obrok';

  @override
  String get newMeal => 'Novi obrok';

  @override
  String get newMealBody => 'Više namirnica, unos jednim dodirom';

  @override
  String get editMeal => 'Izmeni obrok';

  @override
  String get deleteMeal => 'Obriši obrok';

  @override
  String get mealDeleted => 'Obrok je obrisan';

  @override
  String get mealName => 'Naziv obroka';

  @override
  String get mealEmpty => 'Dodaj bar jednu namirnicu.';

  @override
  String get foodSource =>
      'Vrednosti hrane sa liste: U.S. Department of Agriculture, Agricultural Research Service, FoodData Central.';

  @override
  String get getStarted => 'Prvi koraci';

  @override
  String get introTarget => 'Postavi cilj za proteine ili kcal';

  @override
  String get introInstall => 'Dodaj TrainWise na početni ekran';

  @override
  String get introInstallBody =>
      'Otvori meni pregledača i izaberi „Dodaj na početni ekran“ ili „Instaliraj aplikaciju“. TrainWise se tada otvara kao i svaka druga aplikacija, a manja je šansa da pregledač obriše podatke.';

  @override
  String get readyRoutines => 'Gotove rutine';

  @override
  String get readyRoutinesBody =>
      'Izaberi jednu za početak. Sve u njoj možeš da promeniš.';

  @override
  String get showTour => 'Prikaži uvod';

  @override
  String get tourNext => 'Dalje';

  @override
  String get tourStart => 'Počni';

  @override
  String tourPage(int current, int total) {
    return 'Strana $current od $total';
  }

  @override
  String get tourTrainTitle => 'Brz trening';

  @override
  String get tourTrainBody =>
      'Napravi rutine, upiši svaku seriju u nekoliko dodira i prepusti merenje pauze tajmeru.';

  @override
  String get tourExercisesTitle => 'Vežbe';

  @override
  String get tourExercisesBody =>
      'Biblioteka sa slikom za svaku vežbu, a kad nešto nedostaje, dodaj svoju.';

  @override
  String get tourFoodTitle => 'Ishrana';

  @override
  String get tourFoodBody =>
      'Ugrađene namirnice, sopstveni obroci i brzi unos. Krugovi za proteine i kcal pokazuju koliko je danas uneto.';

  @override
  String get tourBodyTitle => 'Telo i ciljevi';

  @override
  String get tourBodyBody =>
      'Beleži težinu i mere, postavi ciljeve i vidi prognozu kada ćeš ih dostići.';

  @override
  String get tourProgressTitle => 'Napredak i rezervna kopija';

  @override
  String get tourProgressBody =>
      'Grafikoni i trend snage. Sve se prvo čuva na ovom uređaju, radi bez interneta i kopira se u Google tabelu na tvom Drive-u.';
}
