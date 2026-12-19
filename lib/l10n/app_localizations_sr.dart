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
  String get soonWorkout => 'Ovde će biti rutine i aktivni trening.';

  @override
  String get soonHistory => 'Ovde će biti tvoji prošli treninzi.';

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
}
