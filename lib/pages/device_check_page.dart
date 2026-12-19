import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app_version.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../services/browser_storage.dart';
import '../services/train_repository.dart';
import '../theme/tw_theme.dart';

void openDeviceCheck(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const DeviceCheckPage()));

/// Proves on a real phone that saved data survives closing the app and that
/// the app opens offline.
class DeviceCheckPage extends StatefulWidget {
  const DeviceCheckPage({super.key});

  @override
  State<DeviceCheckPage> createState() => _DeviceCheckPageState();
}

class _DeviceCheckPageState extends State<DeviceCheckPage> {
  DeviceCheckSummary? _summary;
  bool? _protected;
  int? _savedInMs;
  bool _failed = false;

  TrainRepository get _repository => context.read<AppState>().repository;

  @override
  void initState() {
    super.initState();
    _refresh();
    requestPersistentStorage().then((granted) {
      if (mounted) setState(() => _protected = granted);
    });
  }

  Future<void> _refresh() async {
    final summary = await _repository.deviceChecks();
    if (mounted) setState(() => _summary = summary);
  }

  Future<void> _save() async {
    final watch = Stopwatch()..start();
    try {
      await _repository.addDeviceCheck(DateTime.now());
      watch.stop();
      await _refresh();
      if (!mounted) return;
      setState(() {
        _savedInMs = watch.elapsedMilliseconds;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Device check failed: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final storage = context.read<AppState>().storage;
    final summary = _summary;
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: Text(t.deviceCheck)),
      body: ListView(
        padding: const EdgeInsets.all(TwSpace.m),
        children: [
          Text(t.checkIntro),
          const SizedBox(height: TwSpace.m),
          if (summary != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(TwSpace.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.checkRecords(summary.count),
                      style: text.titleMedium,
                    ),
                    if (summary.last case final last?)
                      Text(
                        t.checkLast(
                          DateFormat.yMMMd(locale).add_Hms().format(last),
                        ),
                      ),
                    if (_savedInMs case final ms?) Text(t.checkDuration(ms)),
                  ],
                ),
              ),
            ),
          if (_failed) ...[
            const SizedBox(height: TwSpace.s),
            Text(
              t.checkSaveFailed,
              style: const TextStyle(color: TwColors.negative),
            ),
          ],
          const SizedBox(height: TwSpace.m),
          FilledButton(onPressed: _save, child: Text(t.checkSave)),
          const SizedBox(height: TwSpace.l),
          Text(t.checkStorage(storage.kind), style: text.bodySmall),
          if (_protected case final value?)
            Text(t.checkProtected(value ? t.yes : t.no), style: text.bodySmall),
          Text(t.checkVersion(appVersion), style: text.bodySmall),
        ],
      ),
    );
  }
}
