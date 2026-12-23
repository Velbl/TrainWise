// Entry point used only to record docs/media/intro.gif: shows the tour page
// alone, without a database or sign-in. Not part of the app.
import 'package:flutter/material.dart';
import 'package:trainwise/l10n/app_localizations.dart';
import 'package:trainwise/pages/tour_page.dart';
import 'package:trainwise/theme/tw_theme.dart';

void main() {
  const lang = String.fromEnvironment('LANG_CODE', defaultValue: 'en');
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTwTheme(),
      locale: const Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TourPage(),
    ),
  );
}
