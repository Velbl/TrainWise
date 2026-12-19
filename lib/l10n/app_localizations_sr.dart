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
  String comingPhase(int phase) {
    return 'Stiže u fazi $phase';
  }

  @override
  String get soonFood => 'Ovde će biti današnji proteini i kalorije.';

  @override
  String get soonBody => 'Ovde će biti tvoja težina i njen sedmodnevni prosek.';

  @override
  String get soonGoals => 'Ovde će biti ciljevi za snagu, težinu i redovnost.';

  @override
  String get soonCharts => 'Ovde će biti trend tvoje ukupne snage.';

  @override
  String get soonHome => 'Ovde će biti pregled današnjeg dana.';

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
}
