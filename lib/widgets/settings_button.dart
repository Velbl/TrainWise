import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../pages/device_check_page.dart';
import '../pages/routine_edit_page.dart';
import '../pages/tour_page.dart';
import '../providers/app_state.dart';
import '../theme/tw_theme.dart';

/// Settings menu in the top-right corner, as in FinWise.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final app = context.watch<AppState>();
    final text = Theme.of(context).textTheme;
    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.settings),
      tooltip: t.settings,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (app.session case final session?) ...[
          PopupMenuItem(
            enabled: false,
            child: Text(session.email, style: text.bodySmall),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          enabled: false,
          height: 32,
          child: Text(t.settingsLanguage, style: text.bodySmall),
        ),
        for (final MapEntry(key: code, value: name)
            in AppState.languages.entries)
          PopupMenuItem(
            value: () => app.setLanguage(code),
            child: Row(
              children: [
                Expanded(child: Text(name)),
                if (code == app.language)
                  const Icon(Icons.check, color: TwColors.accent, size: 20),
              ],
            ),
          ),
        const PopupMenuDivider(),
        if (app.session != null)
          PopupMenuItem(
            value: () => app.setMacros(!app.macros),
            child: Row(
              children: [
                Expanded(child: Text(t.showMacros)),
                if (app.macros)
                  const Icon(Icons.check, color: TwColors.accent, size: 20),
              ],
            ),
          ),
        if (app.session != null)
          PopupMenuItem(
            value: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RepRangesPage()),
            ),
            child: Text(t.repRanges),
          ),
        PopupMenuItem(value: () => openTour(context), child: Text(t.showTour)),
        PopupMenuItem(
          value: () => openDeviceCheck(context),
          child: Text(t.deviceCheck),
        ),
        if (app.session != null)
          PopupMenuItem(
            value: () => _confirmSignOut(context, app),
            child: Text(t.settingsSignOut),
          ),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context, AppState app) async {
    // A last chance to send what still waits; the dialog says what is left.
    if (app.sync.pending > 0) {
      await app.sync.sync().timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
      if (!context.mounted) return;
    }
    final t = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.signOutTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (app.sync.pending > 0) ...[
              Text(
                t.signOutPending(app.sync.pending),
                style: const TextStyle(color: TwColors.negative),
              ),
              const SizedBox(height: TwSpace.s),
            ],
            Text(t.signOutBody),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: TwColors.negative),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t.settingsSignOut),
          ),
        ],
      ),
    );
    if (confirmed == true) await app.signOut();
  }
}
