import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../models/training.dart';
import '../services/progress_repository.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../utils/progress.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import '../widgets/trend_chart.dart';

/// Charts segment: one row of filters, then everything they apply to.
class ChartsPage extends StatefulWidget {
  const ChartsPage({super.key});

  @override
  State<ChartsPage> createState() => _ChartsPageState();
}

class _ChartsPageState extends State<ChartsPage> {
  ChartRange _range = ChartRange.quarter;
  String? _exerciseId;
  TrainingType? _training;
  WeeklyMetric _metric = WeeklyMetric.volume;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final progress = context.progress;
    return LiveData<ProgressData>(
      load: (_) => progress.data(),
      builder: (context, data) {
        if (data.sets.isEmpty) {
          return MessageView(
            icon: Icons.show_chart,
            title: t.noChartsTitle,
            body: t.noChartsBody,
          );
        }
        return _charts(context, data);
      },
    );
  }

  Widget _charts(BuildContext context, ProgressData data) {
    final t = AppLocalizations.of(context);
    final today = DateTime.now();
    final start = _range.start(today);
    // Weeks are shown whole.
    final firstWeek = start == null ? null : weekOf(start);
    final used = {for (final s in data.sets) s.exerciseId};
    final exerciseId = used.contains(_exerciseId) ? _exerciseId : null;
    final exercises = [for (final id in used) data.exercises[id]!]
      ..sort(
        (a, b) =>
            searchKey(a.name(context.language))
                .compareTo(searchKey(b.name(context.language))),
      );
    final sets = [
      for (final s in data.sets)
        if ((exerciseId == null || s.exerciseId == exerciseId) &&
            (_training == null || s.training == _training))
          s,
    ];
    final shown = [
      for (final s in sets)
        if (firstWeek == null || !s.day.isBefore(firstWeek)) s,
    ];
    const gap = SizedBox(height: TwSpace.s);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(12),
      children: [
        RangePicker(
          value: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
        gap,
        Row(
          children: [
            Expanded(
              child: _Filter<String?>(
                value: exerciseId,
                items: [
                  (null, t.allExercises),
                  for (final e in exercises) (e.id, e.name(context.language)),
                ],
                onChanged: (v) => setState(() => _exerciseId = v),
              ),
            ),
            const SizedBox(width: TwSpace.s),
            Expanded(
              child: _Filter<TrainingType?>(
                value: _training,
                items: [
                  (null, t.allTypes),
                  for (final v in TrainingType.values) (v, t.trainingType(v)),
                ],
                onChanged: (v) => setState(() => _training = v),
              ),
            ),
          ],
        ),
        gap,
        if (exerciseId == null)
          _overall(context, data, sets, firstWeek)
        else
          _exercise(context, data, shown),
        gap,
        _weekly(context, sets, firstWeek, today),
        if (shown.isNotEmpty) ...[
          if (_training == null) ...[gap, _TypeShare(shown)],
          if (exerciseId == null) ...[
            gap,
            _MuscleSets(
              shown,
              // Weeks since the first shown set, also those without training.
              weeks: weekly(shown, WeeklyMetric.sets, today).length,
            ),
          ],
        ],
      ],
    );
  }

  Widget _note(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: TwSpace.s),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );

  Widget _overall(
    BuildContext context,
    ProgressData data,
    List<SetFact> sets,
    DateTime? firstWeek,
  ) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final best = weeklyBest(sets, data.weights);
    final points = changeSince(strengthTrend(best), firstWeek);
    return SectionCard(
      title: t.overallStrength,
      children: [
        if (_training == TrainingType.endurance)
          _note(context, t.enduranceNoStrength)
        else if (points.length < 2)
          _note(context, t.strengthSoon)
        else ...[
          Text(
            '${t.signed(points.last.value, decimals: 0)}%',
            style: text.displaySmall,
          ),
          Text(
            t.sinceDate(shortDate(context, points.first.day)),
            style: text.bodySmall,
          ),
          const SizedBox(height: TwSpace.m),
          TrendChart(
            points: points,
            color: TwColors.strength,
            format: (v) => '${t.signed(v)}%',
          ),
          _note(context, t.strengthHow),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () async {
                final id = await Navigator.of(context).push(
                  MaterialPageRoute<String>(
                    builder: (_) => _ExerciseChanges(
                      best: best,
                      data: data,
                      firstWeek: firstWeek,
                    ),
                  ),
                );
                if (id == null || !mounted) return;
                setState(() => _exerciseId = id);
                _scroll.jumpTo(0);
              },
              child: Text(t.exercisesBehind),
            ),
          ),
        ],
      ],
    );
  }

  Widget _exercise(
    BuildContext context,
    ProgressData data,
    List<SetFact> shown,
  ) {
    final t = AppLocalizations.of(context);
    final (measure, days) = dailyBest(shown, data.weights);
    final types = {for (final (_, type) in days) type};
    return SectionCard(
      title: switch (measure) {
        BestMeasure.oneRepMax => t.estimatedMax,
        BestMeasure.reps => t.mostReps,
        BestMeasure.seconds => t.longestSet,
      },
      children: [
        if (days.isEmpty)
          _note(context, t.nothingInRange)
        else ...[
          const SizedBox(height: TwSpace.m),
          TrendChart(
            points: [for (final (p, _) in days) p],
            color: TwColors.strength,
            format: (v) => switch (measure) {
              BestMeasure.oneRepMax => t.rounded(v),
              BestMeasure.reps => t.rounded(v),
              BestMeasure.seconds => formatSeconds(v.round()),
            },
            mark: (i) => (
              TwColors.typeShades[days[i].$2.index],
              t.trainingType(days[i].$2),
            ),
          ),
          const SizedBox(height: TwSpace.s),
          Wrap(
            spacing: TwSpace.m,
            children: [
              for (final type in TrainingType.values)
                if (types.contains(type)) _Key(type),
            ],
          ),
        ],
      ],
    );
  }

  Widget _weekly(
    BuildContext context,
    List<SetFact> sets,
    DateTime? firstWeek,
    DateTime today,
  ) {
    final t = AppLocalizations.of(context);
    final points = [
      for (final p in weekly(sets, _metric, today))
        if (firstWeek == null || !p.day.isBefore(firstWeek)) p,
    ];
    // The current week isn't over, so it would pull the trend down.
    final complete = [
      for (final p in points)
        if (p.day.isBefore(weekOf(today))) p,
    ];
    final trend = complete.length < 3 ? null : trendLine(complete);
    return SectionCard(
      title: t.perWeek,
      children: [
        const SizedBox(height: TwSpace.s),
        _Filter<WeeklyMetric>(
          value: _metric,
          items: [for (final m in WeeklyMetric.values) (m, t.weeklyMetric(m))],
          onChanged: (m) => setState(() => _metric = m),
        ),
        const SizedBox(height: TwSpace.m),
        if (points.isEmpty)
          _note(context, t.nothingInRange)
        else ...[
          TrendChart(
            points: points,
            color: TwColors.strength,
            format: _metric == WeeklyMetric.averageKg
                ? t.rounded
                : (v) => v == v.roundToDouble() ? t.whole(v) : t.rounded(v),
            trend: trend,
            fromZero: _metric != WeeklyMetric.averageKg,
          ),
          if (trend != null) _note(context, t.trendNote),
        ],
      ],
    );
  }
}

/// A compact dropdown.
class _Filter<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  const _Filter({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    padding: const EdgeInsets.only(left: 12, right: TwSpace.xs),
    decoration: BoxDecoration(
      color: TwColors.surfaceHigh,
      borderRadius: BorderRadius.circular(TwRadius.small),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        dropdownColor: TwColors.surfaceHigh,
        borderRadius: BorderRadius.circular(TwRadius.medium),
        style: Theme.of(context).textTheme.bodyMedium,
        items: [
          for (final (v, label) in items)
            DropdownMenuItem(
              value: v,
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) => onChanged(v as T),
      ),
    ),
  );
}

/// Color mark and name of a training type.
class _Key extends StatelessWidget {
  final TrainingType type;
  final String suffix;
  const _Key(this.type, {this.suffix = ''});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: TwColors.typeShades[type.index],
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: TwSpace.s),
      Flexible(
        child: Text(
          '${AppLocalizations.of(context).trainingType(type)}$suffix',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}

class _TypeShare extends StatelessWidget {
  final List<SetFact> sets;
  const _TypeShare(this.sets);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final counts = {
      for (final type in TrainingType.values)
        type: sets.where((s) => s.training == type).length,
    };
    return SectionCard(
      title: t.typeShare,
      children: [
        const SizedBox(height: TwSpace.m),
        Row(
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 112,
                child: PieChart(
                  duration: Duration.zero,
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 36,
                    startDegreeOffset: -90,
                    sections: [
                      for (final MapEntry(key: type, value: n)
                          in counts.entries)
                        if (n > 0)
                          PieChartSectionData(
                            value: n.toDouble(),
                            color: TwColors.typeShades[type.index],
                            radius: 18,
                            showTitle: false,
                          ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: TwSpace.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final MapEntry(key: type, value: n) in counts.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: _Key(
                        type,
                        suffix:
                            '\n${(n / sets.length * 100).round()}% · ${t.setsCount(n)}',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MuscleSets extends StatelessWidget {
  final List<SetFact> sets;
  final int weeks;
  const _MuscleSets(this.sets, {required this.weeks});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final counts = <MuscleGroup, int>{};
    for (final s in sets) {
      counts.update(s.muscle, (n) => n + 1, ifAbsent: () => 1);
    }
    final rows = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return SectionCard(
      title: t.muscleSets,
      children: [
        const SizedBox(height: TwSpace.s),
        for (final MapEntry(key: muscle, value: n) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  child: Text(t.muscle(muscle), style: text.bodySmall),
                ),
                Expanded(
                  child: ValueBar(
                    fraction: n / rows.first.value,
                    color: TwColors.strength,
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    t.rounded(n / weeks),
                    textAlign: TextAlign.end,
                    style: text.labelMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The exercises behind the overall line. Returns the tapped one.
class _ExerciseChanges extends StatelessWidget {
  final Map<String, Map<DateTime, double>> best;
  final ProgressData data;
  final DateTime? firstWeek;
  const _ExerciseChanges({
    required this.best,
    required this.data,
    required this.firstWeek,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rows = [
      for (final MapEntry(key: id, value: weeks) in best.entries)
        if ([
              for (final w in weeks.keys)
                if (firstWeek == null || !w.isBefore(firstWeek!)) w,
            ]..sort()
            case final shown when shown.isNotEmpty)
          (id, weeks[shown.first]!, weeks[shown.last]!),
    ]..sort((a, b) => (b.$3 / b.$2).compareTo(a.$3 / a.$2));
    return Scaffold(
      appBar: AppBar(title: Text(t.exerciseChanges)),
      body: ListView(
        children: [
          for (final (id, first, last) in rows)
            ListTile(
              title: Text(data.exercises[id]!.name(context.language)),
              subtitle: Text(
                t.oneRepMaxChange(t.rounded(first), t.rounded(last)),
              ),
              trailing: Text(
                '${t.signed((last / first - 1) * 100, decimals: 0)}%',
                style: text.labelLarge,
              ),
              onTap: () => Navigator.pop(context, id),
            ),
        ],
      ),
    );
  }
}
