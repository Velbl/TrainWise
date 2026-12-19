import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'pages/login_page.dart';
import 'pages/main_navigation.dart';
import 'providers/app_state.dart';
import 'theme/tw_theme.dart';
import 'widgets/message_view.dart';

class TrainWiseApp extends StatelessWidget {
  final AppState state;
  const TrainWiseApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: state,
      child: Consumer<AppState>(
        builder: (context, app, _) => MaterialApp(
          // A new session starts with a fresh navigation stack.
          key: ValueKey(app.session?.email),
          title: 'TrainWise',
          debugShowCheckedModeBanner: false,
          theme: buildTwTheme(),
          locale: app.locale,
          supportedLocales: AppState.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: !app.storage.isPersistent
              ? const _NoStoragePage()
              : app.session == null
              ? const LoginPage()
              : const MainNavigation(),
        ),
      ),
    );
  }
}

/// Logging into memory only would lose everything, so the app stops here.
class _NoStoragePage extends StatelessWidget {
  const _NoStoragePage();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: MessageView(
      icon: Icons.error_outline,
      iconColor: TwColors.negative,
      title: AppLocalizations.of(context).startFailedTitle,
      body: AppLocalizations.of(context).storageNone,
    ),
  );
}

/// Shown when the local database can't be opened. Never deletes anything.
class StartFailedApp extends StatelessWidget {
  final Object error;
  const StartFailedApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TrainWise',
    debugShowCheckedModeBanner: false,
    theme: buildTwTheme(),
    supportedLocales: AppState.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => Scaffold(
        body: MessageView(
          icon: Icons.error_outline,
          iconColor: TwColors.negative,
          title: AppLocalizations.of(context).startFailedTitle,
          body: '${AppLocalizations.of(context).startFailedBody}\n\n$error',
        ),
      ),
    ),
  );
}
