import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../services/food_repository.dart';
import '../services/progress_repository.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';

extension TrainingContext on BuildContext {
  TrainingRepository get training => read<AppState>().training;
  ProgressRepository get progress => read<AppState>().progress;
  FoodRepository get food => read<AppState>().food;

  /// Language code for names of exercises.
  String get language => Localizations.localeOf(this).languageCode;

  /// Runs a change and says so when it wasn't stored.
  Future<bool> change(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(this);
    final text = AppLocalizations.of(this).notSaved;
    try {
      await action();
      return true;
    } catch (e, stack) {
      debugPrint('Change failed: $e\n$stack');
      messenger.showSnackBar(SnackBar(content: Text(text)));
      return false;
    }
  }

  void showUndo(String message, Future<void> Function() undo) {
    final label = AppLocalizations.of(this).undo;
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(label: label, onPressed: undo),
        ),
      );
  }
}

/// Shows local training data and loads it again after every change. The old
/// data stays on screen meanwhile. While hidden, behind a page or in another
/// tab, it waits: logging a set must not recalculate every chart.
class LiveData<T> extends StatefulWidget {
  final Future<T> Function(TrainingRepository) load;
  final Widget Function(BuildContext, T) builder;

  /// What [load] depends on, e.g. the shown day; a change loads again.
  final Object? argument;
  const LiveData({
    super.key,
    required this.load,
    required this.builder,
    this.argument,
  });

  @override
  State<LiveData<T>> createState() => _LiveDataState<T>();
}

class _LiveDataState<T> extends State<LiveData<T>> {
  StreamSubscription<void>? _changes;
  (T,)? _data;
  Object? _error;
  bool _loading = false, _again = false;
  bool _visible = true, _stale = true;

  @override
  void initState() {
    super.initState();
    _changes = context.training.changes.listen((_) {
      _stale = true;
      if (_visible) _load();
    });
  }

  @override
  void didUpdateWidget(LiveData<T> old) {
    super.didUpdateWidget(old);
    if (widget.argument == old.argument) return;
    _stale = true;
    if (_visible) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled && Visibility.of(context);
    if (_visible && _stale) _load();
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) {
      _again = true;
      return;
    }
    _loading = true;
    do {
      _again = _stale = false;
      try {
        final data = await widget.load(context.training);
        if (!mounted) return;
        setState(() {
          _data = (data,);
          _error = null;
        });
      } catch (e, stack) {
        debugPrint('Loading failed: $e\n$stack');
        if (!mounted) return;
        setState(() => _error = e);
      }
    } while (_again);
    _loading = false;
  }

  @override
  Widget build(BuildContext context) {
    if (_data case (final data,)?) return widget.builder(context, data);
    if (_error case final error?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(TwSpace.m),
          child: Text('$error'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
