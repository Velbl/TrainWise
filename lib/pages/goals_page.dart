import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../models/training.dart';
import '../services/progress_repository.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../utils/progress.dart';
import '../widgets/choices.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import '../widgets/trend_chart.dart';
import 'exercises_page.dart';

/// Name, bar and number of one goal; also used on Home.
class GoalTile extends StatelessWidget {
  final GoalView goal;

  /// Adds dates and explanations below the bar.
  final bool details;
  const GoalTile(this.goal, {super.key, this.details = false});

  String _title(AppLocalizations t, String language) {
    final row = goal.row;
    return switch (row.type) {
      GoalType.bodyWeight => t.goalWeight(t.number(row.target)),
      GoalType.consistency => t.goalWorkouts(row.target.round()),
      GoalType.protein => t.goalProtein(t.whole(row.target)),
      GoalType.kcal => t.goalKcal(t.whole(row.target)),
      GoalType.strength => [
        goal.exercise?.name(language) ?? '–',
        if (goal.exercise?.type == ExerciseType.bodyweight)
          t.setText(
            ExerciseType.bodyweight,
            SetValues(kg: row.target, reps: row.targetReps),
          )
        else
          '${t.number(row.target)} ${t.kg} × ${row.targetReps}',
      ].join(' '),
    };
  }

  String _state(AppLocalizations t) {
    final p = goal.progress;
    final row = goal.row;
    final isDaily = row.type.isFood || row.type == GoalType.consistency;
    if (p.reached && !isDaily) return t.goalReached;
    return switch (p.measure) {
      GoalMeasure.oneRepMax => '${(p.fraction * 100).floor()}%',
      GoalMeasure.reps => t.repsOf(
        t.number(p.current ?? 0),
        t.number(p.target),
      ),
      GoalMeasure.kg =>
        p.current == null ? '–' : t.nowKg(t.rounded(p.current!)),
      GoalMeasure.protein => t.todayAmount('${t.whole(p.current ?? 0)} g'),
      GoalMeasure.kcal => t.todayAmount(t.kcalAmount(t.whole(p.current ?? 0))),
      GoalMeasure.workouts => t.countOf(
        t.number(p.current ?? 0),
        t.number(p.target),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = goal.progress;
    final row = goal.row;
    final notes = [
      if (row.type == GoalType.strength)
        if (p.current == null)
          t.noSetsYet
        else if (p.measure == GoalMeasure.oneRepMax)
          t.oneRepMaxOf(t.rounded(p.current!), t.rounded(p.target)),
      if (row.trainingType case final type?) t.trainingType(type),
      if (goal.streak > 0) t.weekStreak(goal.streak),
      if (goal.average case final average?)
        t.averageLogged(
          row.type == GoalType.kcal
              ? t.kcalAmount(t.whole(average))
              : '${t.whole(average)} g',
          goal.loggedDays,
        ),
      if (row.targetDate case final day?)
        t.targetDay(shortDate(context, dayFromKey(day))),
      if (p.projected case final day?) t.projection(shortDate(context, day)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _title(t, context.language),
                maxLines: details ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ),
            const SizedBox(width: TwSpace.s),
            if (p.reached) ...[
              const Icon(Icons.check, size: 18, color: TwColors.positive),
              const SizedBox(width: TwSpace.xs),
            ],
            Text(_state(t), style: text.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        ValueBar(
          fraction: p.fraction,
          color: p.reached
              ? TwColors.positive
              : switch (row.type) {
                  GoalType.strength => TwColors.strength,
                  GoalType.bodyWeight => TwColors.body,
                  GoalType.consistency => TwColors.accent,
                  GoalType.protein || GoalType.kcal => TwColors.food,
                },
        ),
        if (details)
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(top: TwSpace.xs),
              child: Text(note, style: text.bodySmall),
            ),
      ],
    );
  }
}

/// Opens a goal, or a new one of [type].
Future<void> openGoal(
  BuildContext context, {
  GoalView? goal,
  GoalType? type,
}) async {
  final progress = context.progress;
  final navigator = Navigator.of(context);
  final weight = await progress.weightNow();
  final taken = {for (final g in await progress.goals()) g.row.type};
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) =>
          GoalEditPage(goal: goal, type: type, weightNow: weight, taken: taken),
    ),
  );
}

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final progress = context.progress;
    return LiveData<List<GoalView>>(
      load: (_) => progress.goals(),
      builder: (context, goals) {
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (goals.isEmpty)
              MessageView(
                icon: Icons.flag,
                title: t.noGoalsTitle,
                body: t.noGoalsBody,
              ),
            for (final g in goals)
              Padding(
                padding: const EdgeInsets.only(bottom: TwSpace.s),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => openGoal(context, goal: g),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: GoalTile(g, details: true),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: TwSpace.s),
            FilledButton(
              onPressed: () => openGoal(context),
              child: Text(t.newGoal),
            ),
          ],
        );
      },
    );
  }
}

class GoalEditPage extends StatefulWidget {
  final GoalView? goal;

  /// Chosen at first for a new goal.
  final GoalType? type;

  /// 7-day average, null when no weight was logged.
  final double? weightNow;

  /// Types that already have a goal; all but lifts exist once.
  final Set<GoalType> taken;
  const GoalEditPage({
    super.key,
    this.goal,
    this.type,
    required this.weightNow,
    required this.taken,
  });

  @override
  State<GoalEditPage> createState() => _GoalEditPageState();
}

class _GoalEditPageState extends State<GoalEditPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.goal?.row;
  late GoalType _type = _old?.type ?? widget.type ?? GoalType.strength;
  late ExerciseRow? _exercise = widget.goal?.exercise;
  late TrainingType? _training = _old?.trainingType;
  late DateTime? _targetDate = _old?.targetDate == null
      ? null
      : dayFromKey(_old!.targetDate!);
  late final _target = TextEditingController(
    text: _old == null || _type == GoalType.consistency
        ? ''
        : formatNumber(_old.target, context.language),
  );
  late final _reps = TextEditingController(
    text: _old?.targetReps?.toString() ?? '',
  );
  final _weight = TextEditingController();
  late int _perWeek = _old?.type == GoalType.consistency
      ? _old!.target.round()
      : 3;
  String? _exerciseError;

  @override
  void dispose() {
    for (final c in [_target, _reps, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isBodyweight => _exercise?.type == ExerciseType.bodyweight;

  Future<void> _pick() async {
    final t = AppLocalizations.of(context);
    final picked = await pickExercise(context);
    if (picked == null || !mounted) return;
    setState(() {
      final timed = picked.type == ExerciseType.time;
      _exerciseError = timed ? t.noTimeGoals : null;
      if (!timed) _exercise = picked;
    });
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final noExercise = _type == GoalType.strength && _exercise == null;
    if (noExercise) setState(() => _exerciseError ??= t.chooseExercise);
    if (!_form.currentState!.validate() || noExercise) return;
    final progress = context.progress;
    final base = _old ?? progress.newGoal(_type);
    final date = Value(_targetDate == null ? null : dayKey(_targetDate!));
    final target = parseNumber(_target.text) ?? 0;
    final typedNow = parseNumber(_weight.text);
    final row = switch (_type) {
      GoalType.strength => base.copyWith(
        exerciseId: Value(_exercise!.id),
        trainingType: Value(_training),
        target: target,
        targetReps: Value(int.parse(_reps.text.trim())),
        targetDate: date,
      ),
      GoalType.bodyWeight => () {
        final now = widget.weightNow ?? typedNow!;
        // A new target starts from today's weight.
        final start = _old?.target == target ? _old?.startValue ?? now : now;
        return base.copyWith(
          target: target,
          startValue: Value(start),
          startDate: _old?.target == target ? null : dayKey(progress.today),
          direction: target < start ? GoalDirection.down : GoalDirection.up,
          targetDate: date,
        );
      }(),
      GoalType.consistency => base.copyWith(target: _perWeek.toDouble()),
      GoalType.protein || GoalType.kcal => base.copyWith(target: target),
    };
    final saved = await context.change(() async {
      if (_type == GoalType.bodyWeight && widget.weightNow == null) {
        await progress.saveBody(progress.today, {BodyMetric.weight: typedNow!});
      }
      await progress.saveGoal(row);
    });
    if (saved && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final progress = context.progress;
    final id = _old!.id;
    final done = await context.change(
      () => progress.setGoalDeleted(id, deleted: true),
    );
    if (!done || !mounted) return;
    context.showUndo(
      t.goalDeleted,
      () => progress.setGoalDeleted(id, deleted: false),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: TwSpace.m);
    Widget number(
      TextEditingController c,
      String label, {
      required double min,
      required double max,
      bool whole = false,
    }) => TextFormField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: !whole),
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final value = whole
            ? int.tryParse((v ?? '').trim())?.toDouble()
            : parseNumber(v ?? '');
        return value == null || value < min || value > max
            ? t.valueBetween(t.number(min), t.number(max))
            : null;
      },
    );
    final (lowKg, highKg) = BodyMetric.weight.limits;
    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? t.newGoal : t.editGoal),
        actions: [
          if (_old != null)
            IconButton(
              tooltip: t.deleteGoal,
              icon: const Icon(Icons.delete_outline),
              color: TwColors.negative,
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(TwSpace.m),
          children: [
            if (_old == null) ...[
              Wrap(
                spacing: TwSpace.s,
                children: [
                  for (final (type, label) in [
                    (GoalType.strength, t.goalLift),
                    (GoalType.bodyWeight, t.bodyWeight),
                    (GoalType.consistency, t.goalWeekly),
                    (GoalType.protein, t.protein),
                    (GoalType.kcal, t.kcal),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _type == type,
                      onSelected:
                          type != GoalType.strength &&
                              widget.taken.contains(type)
                          ? null
                          : (_) => setState(() {
                              _type = type;
                              _target.clear();
                            }),
                    ),
                ],
              ),
              gap,
            ],
            ...switch (_type) {
              GoalType.strength => [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    title: Text(
                      _exercise?.name(context.language) ?? t.chooseExercise,
                    ),
                    subtitle: _exerciseError == null
                        ? null
                        : Text(
                            _exerciseError!,
                            style: text.bodySmall?.copyWith(
                              color: TwColors.negative,
                            ),
                          ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: TwColors.textMuted,
                    ),
                    onTap: _pick,
                  ),
                ),
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: number(
                        _target,
                        _isBodyweight ? t.addedKgField : t.kgField,
                        min: _isBodyweight ? 0 : 0.5,
                        max: 999,
                      ),
                    ),
                    const SizedBox(width: TwSpace.s),
                    Expanded(
                      flex: 2,
                      child: number(
                        _reps,
                        t.repsField,
                        min: 1,
                        max: 200,
                        whole: true,
                      ),
                    ),
                  ],
                ),
                gap,
                Text(t.trainingTypeLabel, style: text.bodySmall),
                const SizedBox(height: TwSpace.xs),
                Wrap(
                  spacing: TwSpace.s,
                  children: [
                    for (final type in [null, ...TrainingType.values])
                      ChoiceChip(
                        label: Text(
                          type == null ? t.anyType : t.trainingType(type),
                        ),
                        selected: _training == type,
                        onSelected: (_) => setState(() => _training = type),
                      ),
                  ],
                ),
                const SizedBox(height: TwSpace.xs),
                Text(t.goalTypeHelp, style: text.bodySmall),
              ],
              GoalType.bodyWeight => [
                number(_target, t.targetWeight, min: lowKg, max: highKg),
                if (widget.weightNow case final now?)
                  Padding(
                    padding: const EdgeInsets.only(top: TwSpace.xs),
                    child: Text(
                      '${t.sevenDayAverage}: ${t.nowKg(t.rounded(now))}',
                      style: text.bodySmall,
                    ),
                  )
                else ...[
                  gap,
                  number(_weight, t.currentWeight, min: lowKg, max: highKg),
                ],
              ],
              GoalType.consistency => [
                NumberStepper(
                  label: t.workoutsPerWeek,
                  value: _perWeek,
                  max: 14,
                  onChanged: (v) => setState(() => _perWeek = v),
                ),
              ],
              GoalType.protein => [
                number(_target, t.proteinTarget, min: 10, max: 500),
              ],
              GoalType.kcal => [
                number(_target, t.kcalTarget, min: 500, max: 10000),
                const SizedBox(height: TwSpace.xs),
                Text(t.kcalTargetHelp, style: text.bodySmall),
              ],
            },
            if (_type == GoalType.strength || _type == GoalType.bodyWeight)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.targetDateOptional),
                subtitle: _targetDate == null
                    ? null
                    : Text(shortDate(context, _targetDate!)),
                trailing: _targetDate == null
                    ? const Icon(Icons.calendar_today, size: 20)
                    : IconButton(
                        tooltip: t.clearDate,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _targetDate = null),
                      ),
                onTap: () async {
                  final today = DateUtils.dateOnly(DateTime.now());
                  final old = _targetDate;
                  final day = await showDatePicker(
                    context: context,
                    initialDate: old ?? DateTime(today.year, today.month + 3),
                    firstDate: old != null && old.isBefore(today) ? old : today,
                    lastDate: DateTime(today.year + 10),
                  );
                  if (day != null && mounted) setState(() => _targetDate = day);
                },
              ),
            const SizedBox(height: TwSpace.l),
            FilledButton(onPressed: _save, child: Text(t.save)),
          ],
        ),
      ),
    );
  }
}
