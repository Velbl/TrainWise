import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/labels.dart';
import '../widgets/choices.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import 'exercises_page.dart';

Future<void> openRoutine(BuildContext context, String id) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => RoutineEditPage(id: id)));

/// Exercises of a routine: add, reorder, sets, reps and training type. Every
/// change is stored at once.
class RoutineEditPage extends StatelessWidget {
  final String id;
  const RoutineEditPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) =>
      LiveData<(RoutineView?, Map<TrainingType, RepRange>)>(
        load: (repo) async => (
          (await repo.routines()).where((r) => r.row.id == id).firstOrNull,
          await repo.repRanges(),
        ),
        builder: (context, data) => switch (data) {
          (final routine?, final ranges) => _Routine(routine, ranges),
          _ => const Scaffold(),
        },
      );
}

class _Routine extends StatefulWidget {
  final RoutineView routine;
  final Map<TrainingType, RepRange> ranges;
  const _Routine(this.routine, this.ranges);

  @override
  State<_Routine> createState() => _RoutineState();
}

class _RoutineState extends State<_Routine> {
  /// Own copy, so a dragged row stays where it was dropped.
  late List<RoutineItem> _items = widget.routine.items;

  @override
  void didUpdateWidget(_Routine old) {
    super.didUpdateWidget(old);
    _items = widget.routine.items;
  }

  Future<void> _add() async {
    final exercise = await pickExercise(context);
    if (exercise == null || !mounted) return;
    await context.change(
      () =>
          context.training.addRoutineExercise(widget.routine.row.id, exercise),
    );
  }

  Future<void> _rename() async {
    final name = await askText(
      context,
      title: AppLocalizations.of(context).routineName,
      initial: widget.routine.row.name,
    );
    if (name == null || !mounted) return;
    await context.change(
      () => context.training.renameRoutine(widget.routine.row.id, name),
    );
  }

  Future<void> _archive() async {
    final t = AppLocalizations.of(context);
    final repo = context.training;
    final id = widget.routine.row.id;
    if (!await context.change(() => repo.archiveRoutine(id)) || !mounted) {
      return;
    }
    context.showUndo(
      t.routineArchived,
      () => repo.archiveRoutine(id, archived: false),
    );
    Navigator.of(context).pop();
  }

  Future<void> _edit(RoutineItem item) async {
    final row = await showModalBottomSheet<RoutineExerciseRow>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ItemSheet(item: item, ranges: widget.ranges),
    );
    if (row == null || !mounted) return;
    final t = AppLocalizations.of(context);
    final repo = context.training;
    if (row.deletedAt == null) {
      await context.change(() => repo.saveRoutineExercise(row));
    } else if (await context.change(
          () => repo.removeRoutineExercise(item.row),
        ) &&
        mounted) {
      context.showUndo(
        t.exerciseRemoved,
        () => repo.undoRemoveRoutineExercise(item.row),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine.row.name),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: t.more,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(value: _rename, child: Text(t.renameRoutine)),
              PopupMenuItem(
                value: _archive,
                child: Text(
                  t.archiveRoutine,
                  style: const TextStyle(color: TwColors.negative),
                ),
              ),
            ],
          ),
        ],
      ),
      body: _items.isEmpty
          ? MessageView(
              icon: Icons.playlist_add,
              title: t.routineEmpty,
              body: t.emptyWorkoutBody,
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(12),
              buildDefaultDragHandles: false,
              itemCount: _items.length,
              onReorderItem: (from, to) {
                final items = [..._items];
                items.insert(to, items.removeAt(from));
                setState(() => _items = items);
                context.change(
                  () => context.training.reorderRoutine(widget.routine.row.id, [
                    for (final i in items) i.row.id,
                  ]),
                );
              },
              itemBuilder: (context, index) {
                final item = _items[index];
                final row = item.row;
                final reps = row.repsMin == null
                    ? widget.ranges[row.trainingType]!
                    : RepRange(row.repsMin!, row.repsMax);
                return Padding(
                  key: ValueKey(row.id),
                  padding: const EdgeInsets.only(bottom: TwSpace.s),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      title: Text(item.exercise.name(context.language)),
                      subtitle: Text(
                        [
                          t.trainingType(row.trainingType),
                          if (item.exercise.type == ExerciseType.time)
                            t.setsCount(row.targetSets)
                          else
                            '${row.targetSets} × ${reps.label}',
                        ].join(' · '),
                        style: text.bodySmall,
                      ),
                      trailing: ReorderableDragStartListener(
                        index: index,
                        child: const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.drag_handle,
                            color: TwColors.textMuted,
                          ),
                        ),
                      ),
                      onTap: () => _edit(item),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(onPressed: _add, child: Text(t.addExercise)),
        ),
      ),
    );
  }
}

class _ItemSheet extends StatefulWidget {
  final RoutineItem item;
  final Map<TrainingType, RepRange> ranges;
  const _ItemSheet({required this.item, required this.ranges});

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late RoutineExerciseRow _row = widget.item.row;

  void _reps(int? min, int? max) => setState(
    () => _row = _row.copyWith(repsMin: Value(min), repsMax: Value(max)),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final suggested = widget.ranges[_row.trainingType]!;
    final min = _row.repsMin;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item.exercise.name(context.language),
              style: text.titleLarge,
            ),
            const SizedBox(height: TwSpace.m),
            TrainingTypePicker(
              value: _row.trainingType,
              onChanged: (type) =>
                  setState(() => _row = _row.copyWith(trainingType: type)),
            ),
            const SizedBox(height: TwSpace.s),
            NumberStepper(
              label: t.targetSets,
              value: _row.targetSets,
              max: 20,
              onChanged: (v) =>
                  setState(() => _row = _row.copyWith(targetSets: v)),
            ),
            if (widget.item.exercise.type != ExerciseType.time)
              if (min == null)
                Row(
                  children: [
                    Expanded(child: Text(t.suggestedReps(suggested.label))),
                    TextButton(
                      onPressed: () =>
                          _reps(suggested.min, suggested.max ?? suggested.min),
                      child: Text(t.customReps, textAlign: TextAlign.end),
                    ),
                  ],
                )
              else ...[
                NumberStepper(
                  label: t.repsFrom,
                  value: min,
                  onChanged: (v) {
                    final max = _row.repsMax ?? v;
                    _reps(v, max < v ? v : max);
                  },
                ),
                NumberStepper(
                  label: t.repsTo,
                  value: _row.repsMax ?? min,
                  min: min,
                  onChanged: (v) => _reps(min, v),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _reps(null, null),
                    child: Text(t.useSuggested),
                  ),
                ),
              ],
            const SizedBox(height: TwSpace.m),
            FilledButton(
              onPressed: () => Navigator.pop(context, _row),
              child: Text(t.save),
            ),
            const SizedBox(height: TwSpace.s),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: TwColors.negative),
              onPressed: () => Navigator.pop(
                context,
                _row.copyWith(deletedAt: const Value(1)),
              ),
              child: Text(t.removeExercise),
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings: suggested reps for each training type.
class RepRangesPage extends StatelessWidget {
  const RepRangesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).repRanges)),
    body: const _RepRanges(),
  );
}

class _RepRanges extends StatefulWidget {
  const _RepRanges();

  @override
  State<_RepRanges> createState() => _RepRangesState();
}

class _RepRangesState extends State<_RepRanges> {
  Map<TrainingType, RepRange>? _ranges;

  @override
  void initState() {
    super.initState();
    context.training.repRanges().then((r) {
      if (mounted) setState(() => _ranges = r);
    });
  }

  void _set(TrainingType type, RepRange range) {
    setState(() => _ranges = {..._ranges!, type: range});
    context.change(() => context.training.setRepRange(type, range));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ranges = _ranges;
    if (ranges == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(t.repRangesBody, style: text.bodySmall),
        const SizedBox(height: TwSpace.m),
        for (final MapEntry(key: type, value: r) in ranges.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: TwSpace.s),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.trainingType(type), style: text.titleMedium),
                    NumberStepper(
                      label: t.repsFrom,
                      value: r.min,
                      onChanged: (v) => _set(
                        type,
                        RepRange(v, r.max != null && r.max! < v ? v : r.max),
                      ),
                    ),
                    if (r.max case final max?)
                      NumberStepper(
                        label: t.repsTo,
                        value: max,
                        min: r.min,
                        onChanged: (v) => _set(type, RepRange(r.min, v)),
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.noUpperLimit),
                      value: r.max == null,
                      onChanged: (none) =>
                          _set(type, RepRange(r.min, none ? null : r.min + 4)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
