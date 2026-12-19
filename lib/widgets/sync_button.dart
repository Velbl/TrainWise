import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../services/sync_service.dart';
import '../theme/tw_theme.dart';

/// Small cloud next to settings: grey while all is well or just waiting,
/// orange when the user should look.
class SyncButton extends StatelessWidget {
  const SyncButton({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.read<AppState>().sync;
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) => IconButton(
        tooltip: AppLocalizations.of(context).sync,
        color: sync.needsAttention ? TwColors.warning : TwColors.textMuted,
        icon: Icon(
          sync.isRunning
              ? Icons.cloud_sync_outlined
              : sync.needsAttention
              ? Icons.cloud_off
              : sync.pending > 0
              ? Icons.cloud_upload_outlined
              : Icons.cloud_done_outlined,
        ),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _SyncDialog(),
        ),
      ),
    );
  }
}

class _SyncDialog extends StatefulWidget {
  const _SyncDialog();

  @override
  State<_SyncDialog> createState() => _SyncDialogState();
}

class _SyncDialogState extends State<_SyncDialog> {
  bool _busy = false, _wrongAccount = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _wrongAccount = false;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      debugPrint('Sync action failed: $e');
      _error = '$e';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final app = context.read<AppState>();
    final sync = app.sync;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final running = sync.isRunning || _busy;
        final problem = switch (sync.problem) {
          null => null,
          SyncProblem.unreachable => t.syncUnreachable,
          SyncProblem.signInNeeded => t.syncSignIn,
          SyncProblem.sheetMissing => t.syncMissing,
          SyncProblem.incompatible => t.syncIncompatible,
        };
        final detail = _error ?? sync.problemDetail;
        final locale = Localizations.localeOf(context).toString();
        final (label, action) = switch (sync.problem) {
          SyncProblem.signInNeeded => (
            t.syncReconnect,
            () async {
              final right = await app.reconnect();
              if (mounted) setState(() => _wrongAccount = !right);
            },
          ),
          SyncProblem.sheetMissing => (t.syncNewSheet, app.replaceSheet),
          _ => (t.syncNow, () => sync.sync(pull: true)),
        };
        return AlertDialog(
          title: Text(t.sync),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (running)
                  Text(t.syncRunning)
                else if (sync.pending > 0) ...[
                  Text(t.syncPending(sync.pending)),
                  Text(t.syncSafe, style: text.bodySmall),
                ] else if (problem == null)
                  Text(t.syncOk),
                if (!running && problem != null) ...[
                  const SizedBox(height: TwSpace.s),
                  Text(
                    problem,
                    style: const TextStyle(color: TwColors.warning),
                  ),
                ],
                if (_wrongAccount) ...[
                  const SizedBox(height: TwSpace.s),
                  Text(
                    t.syncWrongAccount(app.session?.email ?? ''),
                    style: const TextStyle(color: TwColors.negative),
                  ),
                ],
                if (sync.lastSuccess case final last?) ...[
                  const SizedBox(height: TwSpace.s),
                  Text(
                    t.syncLast(DateFormat.MMMd(locale).add_Hm().format(last)),
                    style: text.bodySmall,
                  ),
                ],
                if (!running && detail != null) ...[
                  const SizedBox(height: TwSpace.s),
                  Text(
                    detail,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      color: TwColors.textDisabled,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.close),
            ),
            TextButton(
              onPressed: running ? null : () => _run(action),
              child: Text(label),
            ),
          ],
        );
      },
    );
  }
}
