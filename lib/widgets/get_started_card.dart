import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../pages/body_page.dart';
import '../pages/goals_page.dart';
import '../pages/routines_page.dart';
import '../providers/app_state.dart';
import '../services/browser_storage.dart';
import '../services/progress_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/app_nav.dart';

/// First steps for a new user, on Home. Each one is ticked off from the data
/// itself; the card goes away when all are done or when it is closed.
class GetStartedCard extends StatelessWidget {
  final HomeData home;
  const GetStartedCard(this.home, {super.key});

  static bool isShown(BuildContext context, HomeData home) =>
      !context.watch<AppState>().introClosed &&
      !(_hasRoutine(home) && _hasTarget(home) && _hasWeight(home));

  static bool _hasRoutine(HomeData home) => home.next != null;
  static bool _hasTarget(HomeData home) =>
      home.targets.protein != null || home.targets.kcal != null;
  static bool _hasWeight(HomeData home) => home.data.weights.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget step(bool done, String title, VoidCallback onTap) => Semantics(
      checked: done,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        leading: Icon(
          done ? Icons.check_circle : Icons.circle_outlined,
          color: done ? TwColors.accent : TwColors.textMuted,
        ),
        title: Text(
          title,
          style: text.bodyMedium?.copyWith(
            color: done ? TwColors.textMuted : null,
          ),
        ),
        trailing: done
            ? null
            : const Icon(Icons.chevron_right, color: TwColors.textMuted),
        onTap: done ? null : onTap,
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: 14),
              Expanded(child: Text(t.getStarted, style: text.titleMedium)),
              IconButton(
                tooltip: t.close,
                color: TwColors.textMuted,
                icon: const Icon(Icons.close),
                onPressed: context.read<AppState>().closeIntro,
              ),
            ],
          ),
          step(_hasRoutine(home), t.noRoutinesTitle, () {
            AppNav.goTo(AppNav.train, 0);
            chooseTemplate(context);
          }),
          step(
            _hasTarget(home),
            t.introTarget,
            () => openGoal(context, type: GoalType.protein),
          ),
          step(
            _hasWeight(home),
            t.noWeightTitle,
            () => logBody(context, BodyMetric.weight),
          ),
          if (runsInBrowserTab)
            step(
              false,
              t.introInstall,
              () => showDialog<void>(
                context: context,
                builder: (dialog) => AlertDialog(
                  title: Text(t.introInstall),
                  content: Text(t.introInstallBody),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialog),
                      child: Text(t.close),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
