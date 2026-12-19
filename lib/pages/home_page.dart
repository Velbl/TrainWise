import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../services/progress_repository.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/app_nav.dart';
import '../utils/labels.dart';
import '../utils/progress.dart';
import '../widgets/food_widgets.dart';
import '../widgets/get_started_card.dart';
import '../widgets/live_data.dart';
import '../widgets/settings_button.dart';
import '../widgets/sync_button.dart';
import '../widgets/trend_chart.dart';
import 'body_page.dart';
import 'food_page.dart';
import 'goals_page.dart';
import 'routines_page.dart';

/// Today at a glance. Tiles open the real tabs.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final progress = context.progress;
    const gap = SizedBox(height: TwSpace.s);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TrainWise', style: text.titleLarge),
            Text(
              toBeginningOfSentenceCase(
                DateFormat.MMMMEEEEd(locale).format(DateTime.now()),
              ),
              style: text.bodySmall,
            ),
          ],
        ),
        actions: const [SyncButton(), SettingsButton()],
      ),
      body: LiveData<HomeData>(
        load: (_) => progress.home(),
        builder: (context, home) {
          // The daily food targets have their own rings.
          final goals = [
            for (final g in home.goals)
              if (!g.row.type.isFood) g,
          ];
          final intro = GetStartedCard.isShown(context, home);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // A workout in progress is resumed from the bar below.
              if (!home.isTraining && (home.next != null || !intro)) ...[
                _Next(home),
                gap,
              ],
              if (intro) ...[GetStartedCard(home), gap],
              Row(
                children: [
                  for (final (type, value, target) in [
                    (GoalType.protein, home.food.protein, home.targets.protein),
                    (GoalType.kcal, home.food.kcal, home.targets.kcal),
                  ]) ...[
                    if (type == GoalType.kcal) const SizedBox(width: TwSpace.s),
                    Expanded(
                      child: TargetRing(
                        isKcal: type == GoalType.kcal,
                        value: value,
                        target: target,
                        onTap: () => target == null
                            ? openTarget(context, type, target)
                            : AppNav.goTo(AppNav.food),
                      ),
                    ),
                  ],
                ],
              ),
              gap,
              _Week(home),
              gap,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _Weight(home.data.weights)),
                    const SizedBox(width: TwSpace.s),
                    Expanded(child: _Strength(home.data)),
                  ],
                ),
              ),
              gap,
              SectionCard(
                title: t.segGoals,
                onTap: () => AppNav.goTo(AppNav.progress, 0),
                children: [
                  if (goals.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: TwSpace.xs),
                      child: Text(t.noGoalsTitle, style: text.bodySmall),
                    ),
                  for (final g in goals)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: GoalTile(g),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Next extends StatelessWidget {
  final HomeData home;
  const _Next(this.home);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final next = home.next;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => AppNav.goTo(AppNav.train, 0),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next == null
                          ? t.noRoutinesTitle
                          : t.nextUp(next.row.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    if (next != null)
                      Text(
                        [
                          for (final i in next.items)
                            i.exercise.name(context.language),
                        ].join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                  ],
                ),
              ),
              if (next == null)
                const Icon(Icons.chevron_right, color: TwColors.textMuted)
              else ...[
                const SizedBox(width: TwSpace.s),
                FilledButton(
                  onPressed: () =>
                      startWorkout(context, routineId: next.row.id),
                  child: Text(t.start),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Week extends StatelessWidget {
  final HomeData home;
  const _Week(this.home);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime.now();
    final workouts = home.data.workouts;
    final monday = weekOf(today);
    final done = {for (final d in workouts) dayKey(d)};
    final count = workoutsThisWeek(workouts, today);
    final streak = weekStreak(workouts, home.perWeek ?? 1, today);
    return SectionCard(
      title: t.thisWeek,
      trailing: [
        if (home.perWeek case final target?)
          t.workoutsOf(count, target)
        else
          t.workoutsCount(count),
        if (streak > 1) t.weekStreak(streak),
      ].join(' · '),
      onTap: () => AppNav.goTo(AppNav.train, 1),
      children: [
        const SizedBox(height: TwSpace.s),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: () {
                  final day = DateTime(
                    monday.year,
                    monday.month,
                    monday.day + i,
                  );
                  final trained = done.contains(dayKey(day));
                  final isToday = daysBetween(day, today) == 0;
                  return Column(
                    children: [
                      Text(
                        DateFormat.E(locale).format(day),
                        style: text.labelSmall?.copyWith(
                          color: TwColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: TwSpace.xs),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: trained ? TwColors.accent : null,
                          border: Border.all(
                            width: 2,
                            color: trained || isToday
                                ? TwColors.accent
                                : TwColors.outline,
                          ),
                        ),
                        child: trained
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: TwColors.bg,
                              )
                            : null,
                      ),
                    ],
                  );
                }(),
              ),
          ],
        ),
      ],
    );
  }
}

class _Weight extends StatelessWidget {
  final List<Point> weights;
  const _Weight(this.weights);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final averages = sevenDayAverage(weights);
    final start = ChartRange.quarter.start(DateTime.now())!;
    return SectionCard(
      title: t.bodyWeight,
      onTap: () => AppNav.goTo(AppNav.body),
      children: [
        Text(
          averages.isEmpty ? '–' : '${t.rounded(averages.last.value)} ${t.kg}',
          style: text.headlineSmall,
        ),
        Text(t.sevenDayAverage, style: text.bodySmall),
        const SizedBox(height: TwSpace.s),
        Sparkline(
          points: [
            for (final p in averages)
              if (!p.day.isBefore(start)) p,
          ],
          color: TwColors.body,
        ),
        const SizedBox(height: TwSpace.s),
        OutlinedButton(
          style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => logBody(
            context,
            BodyMetric.weight,
            last: weights.lastOrNull?.value,
          ),
          child: Text(t.weightShort, maxLines: 1),
        ),
      ],
    );
  }
}

class _Strength extends StatelessWidget {
  final ProgressData data;
  const _Strength(this.data);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final points = changeSince(
      strengthTrend(weeklyBest(data.sets, data.weights)),
      weekOf(ChartRange.quarter.start(DateTime.now())!),
    );
    final ready = points.length > 1;
    return SectionCard(
      title: t.strength,
      onTap: () => AppNav.goTo(AppNav.progress, 1),
      children: [
        Text(
          ready ? '${t.signed(points.last.value, decimals: 0)}%' : '–',
          style: text.headlineSmall,
        ),
        Text(
          ready
              ? t.sinceDate(shortDate(context, points.first.day))
              : t.strengthSoon,
          style: text.bodySmall,
        ),
        if (ready) ...[
          const SizedBox(height: TwSpace.s),
          Sparkline(points: points, color: TwColors.strength),
          const SizedBox(height: TwSpace.s),
          Text(t.allExercisesEstimated, style: text.bodySmall),
        ],
      ],
    );
  }
}
