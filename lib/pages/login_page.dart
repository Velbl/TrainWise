import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../theme/tw_theme.dart';
import '../widgets/settings_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final app = context.watch<AppState>();
    final message = switch (app.problem) {
      null => null,
      SignInProblem.cancelled => t.loginCancelled,
      SignInProblem.signInFailed => t.loginFailed,
      SignInProblem.sheetFailed => t.loginSheetFailed,
      SignInProblem.sheetIncompatible => t.loginSheetIncompatible,
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TwColors.bg,
        actions: const [SettingsButton()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(TwSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  Image.asset('images/t_logo.png', width: 100, height: 100),
                  const SizedBox(height: TwSpace.l),
                  Text(
                    'TrainWise',
                    style: text.displaySmall?.copyWith(letterSpacing: -1),
                  ),
                  const SizedBox(height: TwSpace.s),
                  Text.rich(
                    TextSpan(
                      text: t.loginTaglineA,
                      children: [
                        TextSpan(
                          text: t.loginTaglineB,
                          style: const TextStyle(color: TwColors.accent),
                        ),
                      ],
                    ),
                    style: text.titleMedium?.copyWith(
                      color: TwColors.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 56),
                  if (app.step != SignInStep.idle) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: TwSpace.m),
                    Text(switch (app.step) {
                      SignInStep.restoring => t.loginRestoring,
                      SignInStep.preparingSheet => t.loginPreparingSheet,
                      _ => t.loginSigningIn,
                    }, textAlign: TextAlign.center),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: app.signIn,
                        icon: const Icon(Icons.login),
                        label: Text(t.loginContinueGoogle),
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: TwSpace.m),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: TwColors.negative),
                      ),
                    ],
                    if (app.problemDetail case final detail?) ...[
                      const SizedBox(height: TwSpace.s),
                      SelectableText(
                        detail,
                        textAlign: TextAlign.center,
                        style: text.bodySmall,
                      ),
                    ],
                    const SizedBox(height: TwSpace.l),
                    Text(
                      t.loginNote,
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
