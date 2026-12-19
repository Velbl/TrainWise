import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/food.dart';
import '../models/progress.dart';
import '../providers/app_state.dart';
import '../services/food_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/app_nav.dart';
import '../utils/labels.dart';
import '../utils/progress.dart';
import '../widgets/fit_text.dart';
import '../widgets/food_widgets.dart';
import '../widgets/live_data.dart';
import '../widgets/trend_chart.dart';
import 'body_page.dart';
import 'foods_page.dart';
import 'goals_page.dart';

/// Opens the averages, or asks for the target when there is none yet.
void openTarget(BuildContext context, GoalType type, double? target) {
  if (target == null) {
    openGoal(context, type: type);
  } else {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FoodTrendPage()));
  }
}

/// Food tab: one day's totals, foods to log with one tap, and its entries.
class FoodPage extends StatefulWidget {
  const FoodPage({super.key});

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  /// Null means today, also after midnight.
  DateTime? _chosen;
  static const _shortcuts = 6;

  DateTime get _day => _chosen ?? DateUtils.dateOnly(DateTime.now());

  void _go(DateTime day) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (day.isAfter(today)) return;
    setState(() => _chosen = day == today ? null : day);
  }

  Future<void> _copy(DateTime from) async {
    final t = AppLocalizations.of(context);
    final food = context.food;
    final day = _day;
    List<String>? ids;
    await context.change(() async => ids = await food.copyDay(from, day));
    if (ids == null || !mounted) return;
    context.showUndo(
      t.dayCopied,
      () => food.setEntriesDeleted(ids!, deleted: true),
    );
  }

  Future<void> _delete(EntryView entry) async {
    final t = AppLocalizations.of(context);
    final food = context.food;
    final ids = [entry.row.id];
    if (!await context.change(
          () => food.setEntriesDeleted(ids, deleted: true),
        ) ||
        !mounted) {
      return;
    }
    context.showUndo(
      t.entryDeleted,
      () => food.setEntriesDeleted(ids, deleted: false),
    );
  }

  void _edit(EntryView entry, bool macros) {
    final food = context.food;
    final row = entry.row;
    if (row.amount == null || row.unit == null) {
      askNutrition(
        context,
        entry: entry,
        macros: macros,
        onSave: (name, n) => food.changeEntry(entry, name, n),
      );
      return;
    }
    askAmount(
      context,
      title: entry.name(context.language),
      units: [row.unit!],
      usual: (_) => row.amount!,
      nutrition: (amount, _) => entry.nutrition * (amount / row.amount!),
      macros: macros,
      onSave: (amount, _) => food.setAmount(entry, amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final food = context.food;
    final macros = context.select<AppState, bool>((s) => s.macros);
    final day = _day;
    final isToday = _chosen == null;
    const gap = SizedBox(height: TwSpace.s);
    return LiveData<FoodDay>(
      argument: day,
      load: (_) => food.day(day),
      builder: (context, data) {
        final total = data.total;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: t.previousDay,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () =>
                      _go(DateTime(day.year, day.month, day.day - 1)),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final picked = await pickPastDay(context, day);
                      if (picked != null && mounted) _go(picked);
                    },
                    child: Text(isToday ? t.today : shortDate(context, day)),
                  ),
                ),
                IconButton(
                  tooltip: t.nextDay,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: isToday
                      ? null
                      : () => _go(DateTime(day.year, day.month, day.day + 1)),
                ),
              ],
            ),
            Row(
              children: [
                for (final (type, value, target) in [
                  (GoalType.protein, total.protein, data.targets.protein),
                  (GoalType.kcal, total.kcal, data.targets.kcal),
                ]) ...[
                  if (type == GoalType.kcal) const SizedBox(width: TwSpace.s),
                  Expanded(
                    child: TargetRing(
                      isKcal: type == GoalType.kcal,
                      value: value,
                      target: target,
                      onTap: () => openTarget(context, type, target),
                    ),
                  ),
                ],
              ],
            ),
            if (macros)
              Padding(
                padding: const EdgeInsets.only(top: TwSpace.s),
                child: Text(
                  [
                    t.carbsAmount(t.rounded(total.carbs ?? 0)),
                    t.fatAmount(t.rounded(total.fat ?? 0)),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
              ),
            if ((total.protein ?? 0) > maxDailyProtein)
              FormNote(t.proteinTooHigh, color: TwColors.warning),
            gap,
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => openFoods(context, day),
                    child: FitText(t.addFood),
                  ),
                ),
                const SizedBox(width: TwSpace.s),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => askNutrition(
                      context,
                      macros: macros,
                      onSave: (name, n) => food.quickAdd(day, name, n),
                    ),
                    child: FitText(t.quickAdd),
                  ),
                ),
              ],
            ),
            gap,
            if (data.choices.isNotEmpty)
              SectionCard(
                title: t.tapToLog,
                trailing: t.holdForAmount,
                children: [
                  for (final choice in data.choices.take(_shortcuts))
                    ChoiceTile(
                      choice: choice,
                      day: day,
                      macros: macros,
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),
            gap,
            if (data.entries.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(TwSpace.m),
                child: Text(
                  t.nothingEaten,
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
              ),
              if (data.previous case final from?)
                OutlinedButton(
                  onPressed: () => _copy(from),
                  child: Text(t.copyDay(shortDate(context, from))),
                ),
            ] else
              SectionCard(
                title: t.eaten,
                children: [
                  for (final e in data.entries)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      title: Text(e.name(context.language)),
                      subtitle: Text(
                        [
                          if (e.row.amount case final amount?)
                            t.amount(amount, e.row.unit),
                          if (e.food?.row.state case final state?)
                            t.foodState(state),
                          nutritionText(t, e.nutrition, macros: macros),
                        ].join(' · '),
                      ),
                      onTap: () => _edit(e, macros),
                      trailing: IconButton(
                        tooltip: t.delete,
                        color: TwColors.textMuted,
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => _delete(e),
                      ),
                    ),
                ],
              ),
            gap,
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FoodTrendPage()),
              ),
              child: Text(t.foodAverages, textAlign: TextAlign.center),
            ),
          ],
        );
      },
    );
  }
}

/// Protein and kcal over time. Only logged days count.
class FoodTrendPage extends StatefulWidget {
  const FoodTrendPage({super.key});

  @override
  State<FoodTrendPage> createState() => _FoodTrendPageState();
}

class _FoodTrendPageState extends State<FoodTrendPage> {
  ChartRange _range = ChartRange.month;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final food = context.food;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.foodAverages),
        actions: [
          IconButton(
            tooltip: t.segGoals,
            icon: const Icon(Icons.flag_outlined),
            onPressed: () {
              Navigator.pop(context);
              AppNav.goTo(AppNav.progress, 0);
            },
          ),
        ],
      ),
      body: LiveData<(List<DayTotal>, FoodTargets)>(
        load: (_) async => (await food.days(), await food.targets()),
        builder: (context, data) {
          final (days, targets) = data;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              RangePicker(
                value: _range,
                onChanged: (r) => setState(() => _range = r),
              ),
              const SizedBox(height: TwSpace.s),
              _chart(context, t.protein, 'g', [
                for (final d in days)
                  if (d.total.protein case final v?) (day: d.day, value: v),
              ], targets.protein),
              const SizedBox(height: TwSpace.s),
              _chart(context, t.kcal, 'kcal', [
                for (final d in days)
                  if (d.total.kcal case final v?) (day: d.day, value: v),
              ], targets.kcal),
              const SizedBox(height: TwSpace.s),
              Text(t.averageNote, style: Theme.of(context).textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }

  Widget _chart(
    BuildContext context,
    String title,
    String unit,
    List<Point> all,
    double? target,
  ) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final today = DateTime.now();
    final start = _range.start(today);
    // Today isn't over yet and would pull the average down.
    final done = all.where((p) => daysBetween(p.day, today) > 0).toList();
    bool shown(Point p) => start == null || !p.day.isBefore(start);
    final raw = done.where(shown).toList();
    final points = sevenDayAverage(done).where(shown).toList();
    return SectionCard(
      title: title,
      children: raw.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.only(top: TwSpace.s),
                child: Text(t.nothingInRange, style: text.bodySmall),
              ),
            ]
          : [
              Text(
                '${t.whole(raw.fold(0.0, (s, p) => s + p.value) / raw.length)} $unit',
                style: text.displaySmall,
              ),
              Text(
                t.averageOfDays(
                  raw.length,
                  daysBetween(start ?? raw.first.day, today),
                ),
                style: text.bodySmall,
              ),
              const SizedBox(height: TwSpace.m),
              TrendChart(
                points: points,
                raw: raw,
                color: TwColors.food,
                format: t.whole,
                goal: target,
              ),
            ],
    );
  }
}
