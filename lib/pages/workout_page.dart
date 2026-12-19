import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/labels.dart';
import '../widgets/choices.dart';
import '../widgets/fit_text.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import '../widgets/set_dock.dart';
import 'exercises_page.dart';
import 'finish_sheet.dart';

Future<void> openWorkout(BuildContext context, String id) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'workout'),
        builder: (_) => WorkoutPage(id: id),
      ),
    );

/// The workout in progress, and the editor of a past one.
class WorkoutPage extends StatelessWidget {
  final String id;
  const WorkoutPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) => LiveData<(WorkoutView?,)>(
    load: (repo) async => (await repo.workout(id),),
    builder: (context, data) => switch (data.$1) {
      final view? => _Workout(view: view),
      null => const Scaffold(),
    },
  );
}

class _Workout extends StatefulWidget {
  final WorkoutView view;
  const _Workout({required this.view});

  @override
  State<_Workout> createState() => _WorkoutState();
}

class _WorkoutState extends State<_Workout> {
  String? _itemId, _setId;
  SetField? _pad;
  String _buffer = '';

  /// Values on screen that are still being stored, so quick taps add up.
  final Map<String, SetValues> _edits = {};
  int _writes = 0;

  Timer? _clock;
  final _current = GlobalKey();

  bool get _finished => widget.view.row.finishedAt != null;
  List<WorkoutItem> get _items => widget.view.items;

  @override
  void initState() {
    super.initState();
    if (!_finished) {
      _selectNext();
      _clock = Timer.periodic(
        const Duration(seconds: 20),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void didUpdateWidget(_Workout old) {
    super.didUpdateWidget(old);
    if (_writes == 0) _edits.clear();
    if (_itemId == null && !_finished) _selectNext();
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  SetValues _values(SetRow s) => _edits[s.id] ?? s.values;

  WorkoutItem? get _item =>
      _items.where((i) => i.row.id == _itemId).firstOrNull;
  SetRow? get _set => _item?.sets.where((s) => s.id == _setId).firstOrNull;

  /// The first open set after the current one, then anywhere. [justDone] is
  /// not yet marked in the loaded data.
  void _selectNext([String? justDone]) {
    bool open(SetRow s) => !s.done && s.id != justDone;
    _pad = null;
    _buffer = '';
    final at = _items.indexWhere((i) => i.row.id == _itemId);
    if (at >= 0) {
      final sets = _items[at].sets;
      final from = sets.indexWhere((s) => s.id == _setId);
      final next =
          sets.skip(from + 1).where(open).firstOrNull ??
          sets.where(open).firstOrNull;
      if (next != null) {
        _setId = next.id;
        return;
      }
    }
    for (var n = 0; n < _items.length; n++) {
      final item = _items[(at + 1 + n) % _items.length];
      final next = item.sets.where(open).firstOrNull;
      if (next != null) {
        _select(item.row.id, next.id);
        return;
      }
    }
    _setId = null;
  }

  void _select(String itemId, String? setId) {
    final moved = _itemId != itemId;
    _itemId = itemId;
    _setId = setId;
    _pad = null;
    _buffer = '';
    if (moved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _current.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(
            target,
            duration: const Duration(milliseconds: 200),
          );
        }
      });
    }
  }

  Future<void> _store(SetRow set, SetValues v, {bool? done}) async {
    _writes++;
    setState(() => _edits[set.id] = v);
    await context.change(
      () => context.training.updateSet(set.id, v, done: done),
    );
    _writes--;
  }

  /// The first value that is missing, so a set isn't logged without it.
  static SetField? _missing(ExerciseType type, SetValues v) => switch (type) {
    ExerciseType.time => (v.seconds ?? 0) < 1 ? SetField.seconds : null,
    _ when type == ExerciseType.weightReps && v.kg == null => SetField.kg,
    _ => (v.reps ?? 0) < 1 ? SetField.reps : null,
  };

  void _log(WorkoutItem item, SetRow set) {
    final v = _values(set);
    if (_missing(item.exercise.type, v) case final field?) {
      setState(() {
        _pad = field;
        _buffer = '';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    _store(set, v, done: true);
    setState(() {
      if (_finished) {
        _setId = null;
        _pad = null;
      } else {
        _selectNext(set.id);
      }
    });
  }

  void _toggle(WorkoutItem item, SetRow set) {
    if (!set.done) {
      _select(item.row.id, set.id);
      return _log(item, set);
    }
    context.change(() => context.training.setDone(set.id, done: false));
    setState(() => _select(item.row.id, set.id));
  }

  Future<void> _addExercise() async {
    final exercise = await pickExercise(context);
    if (exercise == null || !mounted) return;
    await context.change(() async {
      final id = await context.training.addExercise(
        widget.view.row.id,
        exercise,
      );
      if (mounted) setState(() => _select(id, null));
    });
    _selectFirstOpen();
  }

  Future<void> _swap(WorkoutItem item) async {
    final exercise = await pickExercise(context);
    if (exercise == null || !mounted) return;
    await context.change(() async {
      final id = await context.training.swapExercise(item.row.id, exercise);
      if (mounted) setState(() => _select(id, null));
    });
    _selectFirstOpen();
  }

  /// Selects the first open set of the chosen exercise once it is loaded.
  Future<void> _selectFirstOpen() async {
    for (var i = 0; i < 20 && mounted && _item == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    if (!mounted) return;
    final set = _item?.sets.where((s) => !s.done).firstOrNull;
    setState(() => _setId = set?.id);
  }

  void _skip(WorkoutItem item) {
    final at = _items.indexOf(item);
    for (var n = 1; n < _items.length; n++) {
      final next = _items[(at + n) % _items.length];
      if (next.hasOpenSets) {
        setState(
          () => _select(next.row.id, next.sets.firstWhere((s) => !s.done).id),
        );
        return;
      }
    }
  }

  void _move(WorkoutItem item, int by) {
    final ids = [for (final i in _items) i.row.id];
    final at = ids.indexOf(item.row.id);
    ids
      ..removeAt(at)
      ..insert(at + by, item.row.id);
    context.change(
      () => context.training.reorderExercises(widget.view.row.id, ids),
    );
  }

  Future<void> _remove(WorkoutItem item) async {
    final t = AppLocalizations.of(context);
    final repo = context.training;
    if (!await context.change(() => repo.removeExercise(item.row.id))) return;
    if (!mounted) return;
    setState(() => _itemId = _setId = null);
    context.showUndo(
      t.exerciseRemoved,
      () => repo.undoRemoveExercise(item.row.id),
    );
  }

  Future<void> _deleteSet(SetRow set) async {
    final t = AppLocalizations.of(context);
    final repo = context.training;
    setState(() => _selectNext(set.id));
    if (!await context.change(() => repo.deleteSet(set.id))) return;
    if (mounted) {
      context.showUndo(t.setDeleted, () => repo.undoDeleteSet(set.id));
    }
  }

  Future<void> _note(WorkoutItem item) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => NoteSheet(
      title: item.exercise.name(context.language),
      feeling: item.row.feeling,
      note: item.row.note,
      onSave: (feeling, note) => context.change(
        () => context.training.setExerciseNote(
          item.row.id,
          feeling: feeling,
          note: note,
        ),
      ),
    ),
  );

  Future<void> _finish() async {
    final closed = await showFinishSheet(context, widget.view);
    if (closed && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final view = widget.view;
    final repo = context.training;
    final item = _item, set = _set;
    final progress = t.setsProgress(view.doneSets, view.allSets);
    final locale = Localizations.localeOf(context).toString();
    return PopScope(
      onPopInvokedWithResult: (popped, _) {
        if (popped && _finished) unawaited(repo.tidyWorkout(view.row.id));
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          leading: _finished
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.expand_more),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                view.routineName ?? t.workout,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
              Text(
                _finished
                    ? DateFormat.yMMMEd(locale).format(view.row.startedAt)
                    : '${t.length(DateTime.now().difference(view.row.startedAt))}'
                          ' · $progress',
                style: text.bodySmall,
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: OutlinedButton(
                onPressed: _finished
                    ? () => Navigator.of(context).pop()
                    : _finish,
                child: Text(_finished ? t.done : t.finish),
              ),
            ),
          ],
        ),
        body: _items.isEmpty
            ? Column(
                children: [
                  Expanded(
                    child: MessageView(
                      icon: Icons.fitness_center,
                      title: t.emptyWorkoutTitle,
                      body: t.emptyWorkoutBody,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(TwSpace.m),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _addExercise,
                        child: Text(t.addExercise),
                      ),
                    ),
                  ),
                ],
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final i in _items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: TwSpace.s),
                        child: i.row.id == _itemId
                            ? _CurrentExercise(
                                key: _current,
                                item: i,
                                selectedSet: _setId,
                                values: _values,
                                onType: (type) => context.change(() async {
                                  await repo.setTrainingType(i.row.id, type);
                                  if (mounted) await _selectFirstOpen();
                                }),
                                onSelect: (s) =>
                                    setState(() => _select(i.row.id, s.id)),
                                onToggle: (s) => _toggle(i, s),
                                onWarmup: (s) => context.change(
                                  () => repo.toggleWarmup(s.id),
                                ),
                                onAddSet: () =>
                                    context.change(() => repo.addSet(i.row.id)),
                                onSkip:
                                    _items.any((x) => x != i && x.hasOpenSets)
                                    ? () => _skip(i)
                                    : null,
                                onSwap: () => _swap(i),
                                onNote: () => _note(i),
                                onMoveUp: i == _items.first
                                    ? null
                                    : () => _move(i, -1),
                                onMoveDown: i == _items.last
                                    ? null
                                    : () => _move(i, 1),
                                onRemove: () => _remove(i),
                                onDeleteSet: _deleteSet,
                              )
                            : _OtherExercise(
                                item: i,
                                onTap: () => setState(
                                  () => _select(
                                    i.row.id,
                                    i.sets
                                        .where((s) => !s.done)
                                        .firstOrNull
                                        ?.id,
                                  ),
                                ),
                              ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _addExercise,
                        icon: const Icon(Icons.add),
                        label: Text(t.addExercise),
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: item != null && set != null
            ? SetDock(
                exercise: item.exercise,
                title: item.exercise.name(context.language),
                subtitle: set.warmup
                    ? t.warmup
                    : t.setOf(item.sets.indexOf(set) + 1, item.sets.length),
                current: () => _values(set),
                pad: _pad,
                buffer: _buffer,
                done: set.done,
                onChanged: (v) => _store(set, v),
                onPad: (field) => setState(() {
                  _pad = field;
                  _buffer = '';
                }),
                onKey: (key) {
                  final old = _values(set);
                  final (buffer, v) = typeInto(_pad!, _buffer, key, old);
                  setState(() => _buffer = buffer);
                  if (v != old) _store(set, v);
                },
                onLog: () => _log(item, set),
              )
            : !_finished && view.allSets > 0 && view.doneSets == view.allSets
            ? Material(
                color: TwColors.surface,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      height: 60,
                      child: FilledButton(
                        onPressed: _finish,
                        child: Text(
                          t.finishWorkout,
                          style: text.titleMedium?.copyWith(color: TwColors.bg),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _OtherExercise extends StatelessWidget {
  final WorkoutItem item;
  final VoidCallback onTap;
  const _OtherExercise({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final complete = item.sets.isNotEmpty && !item.hasOpenSets;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.exercise.name(context.language),
                      style: text.labelLarge,
                    ),
                    Text(
                      t.trainingType(item.row.trainingType),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${item.doneSets} / ${item.sets.length}',
                style: text.bodyMedium?.copyWith(
                  color: complete ? TwColors.accent : TwColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentExercise extends StatelessWidget {
  final WorkoutItem item;
  final String? selectedSet;
  final SetValues Function(SetRow) values;
  final ValueChanged<TrainingType> onType;
  final ValueChanged<SetRow> onSelect, onToggle, onWarmup, onDeleteSet;
  final VoidCallback onAddSet, onSwap, onNote, onRemove;
  final VoidCallback? onSkip, onMoveUp, onMoveDown;

  const _CurrentExercise({
    super.key,
    required this.item,
    required this.selectedSet,
    required this.values,
    required this.onType,
    required this.onSelect,
    required this.onToggle,
    required this.onWarmup,
    required this.onDeleteSet,
    required this.onAddSet,
    required this.onSkip,
    required this.onSwap,
    required this.onNote,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final exercise = item.exercise;
    final isTime = exercise.type == ExerciseType.time;
    final last = item.last;
    final selected = item.sets.where((s) => s.id == selectedSet).firstOrNull;
    final note = [
      if (exercise.note.isNotEmpty) exercise.note,
      if (item.row.note.isNotEmpty) item.row.note,
    ].join('\n');
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(exercise.name(context.language), style: text.titleMedium),
            if (!isTime)
              Text(t.suggestedReps(item.reps.label), style: text.bodySmall),
            if (note.isNotEmpty) Text(note, style: text.bodySmall),
            const SizedBox(height: TwSpace.s),
            TrainingTypePicker(value: item.row.trainingType, onChanged: onType),
            const SizedBox(height: TwSpace.s),
            _Row(
              number: FitText(t.set, style: text.bodySmall),
              last: Text(
                last == null || last.type == item.row.trainingType
                    ? t.lastTime
                    : t.lastTimeOther(t.trainingType(last.type)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
              first: Text(
                isTime
                    ? t.kindTime
                    : exercise.type == ExerciseType.bodyweight
                    ? '+ ${t.kg}'
                    : t.kg,
                style: text.bodySmall,
              ),
              second: isTime
                  ? null
                  : FitText(t.repsShort, style: text.bodySmall),
              done: const SizedBox.shrink(),
            ),
            for (final (i, set) in item.sets.indexed) _setRow(context, i, set),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        TextButton(onPressed: onAddSet, child: Text(t.addSet)),
                        TextButton(onPressed: onSkip, child: Text(t.skip)),
                        TextButton(onPressed: onSwap, child: Text(t.swap)),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: t.more,
                  iconColor: TwColors.accent,
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: onNote, child: Text(t.note)),
                    if (onMoveUp != null)
                      PopupMenuItem(value: onMoveUp, child: Text(t.moveUp)),
                    if (onMoveDown != null)
                      PopupMenuItem(value: onMoveDown, child: Text(t.moveDown)),
                    if (selected != null)
                      PopupMenuItem(
                        value: () => onDeleteSet(selected),
                        child: Text(
                          t.deleteSet(item.sets.indexOf(selected) + 1),
                        ),
                      ),
                    PopupMenuItem(
                      value: onRemove,
                      child: Text(
                        t.removeExercise,
                        style: const TextStyle(color: TwColors.negative),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _setRow(BuildContext context, int i, SetRow set) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final v = values(set);
    final type = item.exercise.type;
    final isSelected = set.id == selectedSet;
    final strong = set.done || isSelected;
    final style = text.titleMedium?.copyWith(
      color: strong ? TwColors.text : TwColors.textMuted,
    );
    final lastSets = item.last?.sets ?? const <SetValues>[];
    return Material(
      color: isSelected ? TwColors.surfaceHigh : Colors.transparent,
      borderRadius: BorderRadius.circular(TwRadius.small),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onSelect(set),
        child: SizedBox(
          height: 48,
          child: _Row(
            number: Semantics(
              label: t.warmupToggle(i + 1),
              button: true,
              toggled: set.warmup,
              onTap: () => onWarmup(set),
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onWarmup(set),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: Text(
                      set.warmup ? t.warmupShort : '${i + 1}',
                      style: text.bodyMedium?.copyWith(
                        color: set.warmup
                            ? TwColors.warning
                            : TwColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            last: Text(
              i < lastSets.length ? t.setText(type, lastSets[i]) : '–',
              maxLines: 1,
              style: text.bodySmall,
            ),
            first: FittedBox(
              child: Text(
                type == ExerciseType.time
                    ? t.setText(type, v)
                    : t.weight(type, v.kg),
                style: style,
              ),
            ),
            second: type == ExerciseType.time
                ? null
                : FitText('${v.reps ?? '–'}', style: style),
            done: Semantics(
              label: t.setDone(i + 1),
              button: true,
              checked: set.done,
              child: InkWell(
                onTap: () => onToggle(set),
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    set.done
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 28,
                    color: set.done ? TwColors.accent : TwColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Columns of the set table: number, last time, kg, reps, done.
class _Row extends StatelessWidget {
  final Widget number, last, first, done;
  final Widget? second;
  const _Row({
    required this.number,
    required this.last,
    required this.first,
    required this.second,
    required this.done,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 48, child: Center(child: number)),
      Expanded(child: last),
      SizedBox(width: 64, child: Center(child: first)),
      if (second case final second?)
        SizedBox(width: 48, child: Center(child: second)),
      SizedBox(width: 48, child: Center(child: done)),
    ],
  );
}
