import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/labels.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import 'finish_sheet.dart';
import 'workout_page.dart';

/// History segment: a month calendar and that month's workouts.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime? _chosen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LiveData<List<HistoryEntry>>(
      load: (repo) => repo.history(),
      builder: (context, history) {
        if (history.isEmpty) {
          return MessageView(
            icon: Icons.calendar_month,
            title: t.noHistoryTitle,
            body: t.noHistoryBody,
          );
        }
        final now = DateTime.now();
        final shown = _chosen ?? history.first.row.startedAt;
        final month = DateTime(shown.year, shown.month);
        final entries = [
          for (final h in history)
            if (h.row.startedAt.year == month.year &&
                h.row.startedAt.month == month.month)
              h,
        ];
        void go(int by) =>
            setState(() => _chosen = DateTime(month.year, month.month + by));
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _Calendar(
              month: month,
              today: now,
              days: {
                for (final h in entries.reversed) h.row.startedAt.day: h.row.id,
              },
              onOpen: (id) => openPastWorkout(context, id),
              onPrevious: () => go(-1),
              onNext: month.isBefore(DateTime(now.year, now.month))
                  ? () => go(1)
                  : null,
            ),
            const SizedBox(height: TwSpace.s),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(TwSpace.m),
                child: Text(
                  t.noWorkoutsMonth,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            for (final h in entries) _Entry(h),
          ],
        );
      },
    );
  }
}

class _Calendar extends StatelessWidget {
  final DateTime month, today;

  /// Day of the month -> its first workout.
  final Map<int, String> days;
  final ValueChanged<String> onOpen;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  const _Calendar({
    required this.month,
    required this.today,
    required this.days,
    required this.onOpen,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final length = DateTime(month.year, month.month + 1, 0).day;
    final blanks = month.weekday - 1; // Monday first.
    final weeks = ((blanks + length) / 7).ceil();
    Widget day(int d) {
      if (d < 1 || d > length) return const SizedBox(height: 48);
      final workout = days[d];
      final isToday =
          today.year == month.year &&
          today.month == month.month &&
          today.day == d;
      final circle = Ink(
        width: 36,
        height: 36,
        decoration: ShapeDecoration(
          color: workout == null ? null : TwColors.accent,
          shape: CircleBorder(
            side: isToday
                ? const BorderSide(color: TwColors.accent)
                : BorderSide.none,
          ),
        ),
        child: Center(
          child: FittedBox(
            child: Text(
              '$d',
              style: text.labelMedium?.copyWith(
                color: workout == null ? TwColors.textMuted : TwColors.bg,
              ),
            ),
          ),
        ),
      );
      return SizedBox(
        height: 48,
        child: workout == null
            ? Center(child: circle)
            : Semantics(
                button: true,
                label: DateFormat.MMMMd(locale)
                    .format(DateTime(month.year, month.month, d)),
                excludeSemantics: true,
                onTap: () => onOpen(workout),
                child: InkResponse(
                  radius: 24,
                  onTap: () => onOpen(workout),
                  child: Center(child: circle),
                ),
              ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: t.previousMonth,
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    toBeginningOfSentenceCase(
                      DateFormat.yMMMM(locale).format(month),
                    ),
                    textAlign: TextAlign.center,
                    style: text.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: t.nextMonth,
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        // 1 January 2024 was a Monday.
                        DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
                        style: text.labelSmall?.copyWith(
                          color: TwColors.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var w = 0; w < weeks; w++)
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(child: day(w * 7 + i - blanks + 1)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  final HistoryEntry entry;
  const _Entry(this.entry);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final row = entry.row;
    return Padding(
      padding: const EdgeInsets.only(bottom: TwSpace.s),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openPastWorkout(context, row.id),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.routineName ?? t.workout,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                    ),
                    Text(
                      DateFormat.MMMEd(locale).format(row.startedAt),
                      style: text.bodySmall,
                    ),
                  ],
                ),
                Text(
                  [
                    t.length(row.finishedAt!.difference(row.startedAt)),
                    t.setsCount(entry.sets),
                    if (entry.volume > 0) '${t.whole(entry.volume)} ${t.kg}',
                  ].join(' · '),
                  style: text.bodySmall,
                ),
                const SizedBox(height: TwSpace.xs),
                Text(
                  [
                    for (final (e, type) in entry.exercises)
                      '${e.name(context.language)} (${t.trainingType(type)})',
                  ].join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> openPastWorkout(BuildContext context, String id) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => PastWorkoutPage(id: id)));

/// A finished workout: read, repeat, edit, delete with undo.
class PastWorkoutPage extends StatelessWidget {
  final String id;
  const PastWorkoutPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) => LiveData<(WorkoutView, FinishSummary)?>(
    load: (repo) async {
      final view = await repo.workout(id);
      return view == null ? null : (view, await repo.finishSummary(id));
    },
    builder: (context, data) => switch (data) {
      (final view, final summary) => _page(context, view, summary),
      null => const Scaffold(),
    },
  );

  Future<void> _delete(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final repo = context.training;
    if (!await context.change(() => repo.deleteWorkout(id))) return;
    if (!context.mounted) return;
    context.showUndo(t.workoutDeleted, () => repo.undoDeleteWorkout(id));
    Navigator.of(context).pop();
  }

  Future<void> _repeat(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repo = context.training;
    if (await repo.activeWorkout() != null) {
      messenger.showSnackBar(SnackBar(content: Text(t.finishCurrentFirst)));
      return;
    }
    if (!context.mounted) return;
    String? started;
    await context.change(() async {
      started = await repo.startWorkout(copyOf: id);
    });
    if (started == null) return;
    navigator.popUntil((r) => r.isFirst);
    if (navigator.mounted) await openWorkout(navigator.context, started!);
  }

  Widget _page(BuildContext context, WorkoutView view, FinishSummary summary) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final row = view.row;
    final records = {for (final (e, r) in summary.records) e.id: r};
    return Scaffold(
      appBar: AppBar(
        title: Text(view.routineName ?? t.workout),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: t.more,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => openWorkout(context, id),
                child: Text(t.editWorkout),
              ),
              PopupMenuItem(
                value: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => NoteSheet(
                    title: view.routineName ?? t.workout,
                    feeling: row.feeling,
                    note: row.note,
                    onSave: (feeling, note) => context.change(
                      () => context.training.setWorkoutNote(
                        id,
                        feeling: feeling,
                        note: note,
                      ),
                    ),
                  ),
                ),
                child: Text(t.note),
              ),
              PopupMenuItem(
                value: () => _delete(context),
                child: Text(
                  t.deleteWorkout,
                  style: const TextStyle(color: TwColors.negative),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(TwSpace.m),
        children: [
          Text(
            DateFormat.yMMMMEEEEd(locale).add_Hm().format(row.startedAt),
            style: text.bodySmall,
          ),
          Text(
            [
              t.length(summary.duration),
              t.setsCount(summary.sets),
              if (summary.volume > 0) '${t.whole(summary.volume)} ${t.kg}',
            ].join(' · '),
            style: text.titleMedium,
          ),
          if (row.feeling case final feeling?)
            Text(t.feltLabel(feeling), style: text.bodySmall),
          if (row.note.isNotEmpty) ...[
            const SizedBox(height: TwSpace.s),
            Text(row.note),
          ],
          const SizedBox(height: TwSpace.m),
          for (final item in view.items)
            Padding(
              padding: const EdgeInsets.only(bottom: TwSpace.s),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        item.exercise.name(context.language),
                        style: text.titleMedium,
                      ),
                      Text(
                        [
                          t.trainingType(item.row.trainingType),
                          if (item.row.feeling case final f?) t.feltLabel(f),
                        ].join(' · '),
                        style: text.bodySmall?.copyWith(
                          color: TwColors.strengthText,
                        ),
                      ),
                      if (records[item.exercise.id] case final record?)
                        Text(
                          '${t.newRecord}: ${t.record(record)}',
                          style: text.bodySmall?.copyWith(
                            color: TwColors.positive,
                          ),
                        ),
                      if (item.row.note.isNotEmpty)
                        Text(item.row.note, style: text.bodySmall),
                      const SizedBox(height: TwSpace.xs),
                      for (final (i, s) in item.sets.indexed)
                        if (s.done)
                          Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: Text(
                                  s.warmup ? t.warmupShort : '${i + 1}',
                                  style: text.bodySmall?.copyWith(
                                    color: s.warmup ? TwColors.warning : null,
                                  ),
                                ),
                              ),
                              Text(t.setText(item.exercise.type, s.values)),
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: TwSpace.s),
          FilledButton(
            onPressed: () => _repeat(context),
            child: Text(t.repeatWorkout),
          ),
        ],
      ),
    );
  }
}
