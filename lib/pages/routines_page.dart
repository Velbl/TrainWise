import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database.dart';
import '../data/routine_templates.dart';
import '../l10n/app_localizations.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../widgets/choices.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import 'exercises_page.dart';
import 'routine_edit_page.dart';
import 'workout_page.dart';

Future<void> startWorkout(BuildContext context, {String? routineId}) async {
  String? id;
  await context.change(() async {
    id = await context.training.startWorkout(routineId: routineId);
  });
  if (id != null && context.mounted) await openWorkout(context, id!);
}

/// Offers ready routines and opens the chosen one, to be changed at once.
Future<void> chooseTemplate(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final text = Theme.of(context).textTheme;
  final language = context.language;
  final template = await showModalBottomSheet<RoutineTemplate>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: TwSpace.m),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TwSpace.m),
            child: Text(t.readyRoutines, style: text.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TwSpace.m),
            child: Text(t.readyRoutinesBody, style: text.bodySmall),
          ),
          for (final r in routineTemplates)
            ListTile(
              title: Text(r.name(language)),
              subtitle: Text(
                [for (final e in r.items) language == 'sr' ? e.sr : e.en]
                    .join(', '),
              ),
              trailing: const Icon(Icons.add, color: TwColors.accent),
              onTap: () => Navigator.pop(sheet, r),
            ),
        ],
      ),
    ),
  );
  if (template == null || !context.mounted) return;
  String? id;
  await context.change(() async {
    id = await context.training.createFromTemplate(template, language);
  });
  if (id != null && context.mounted) await openRoutine(context, id!);
}

/// Train tab: routines to start, and the way to exercises.
class RoutinesPage extends StatelessWidget {
  const RoutinesPage({super.key});

  Future<void> _create(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final name = await askText(
      context,
      title: t.newRoutine,
      hint: t.routineNameHint,
    );
    if (name == null || !context.mounted) return;
    String? id;
    await context.change(() async {
      id = await context.training.createRoutine(name);
    });
    if (id != null && context.mounted) await openRoutine(context, id!);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LiveData<(List<RoutineView>, WorkoutRow?)>(
      load: (repo) async => (await repo.routines(), await repo.activeWorkout()),
      builder: (context, data) {
        final (routines, active) = data;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (routines.isEmpty)
              MessageView(
                icon: Icons.fitness_center,
                title: t.noRoutinesTitle,
                body: t.noRoutinesBody,
              ),
            for (final r in routines)
              Padding(
                padding: const EdgeInsets.only(bottom: TwSpace.s),
                child: _RoutineCard(
                  routine: r,
                  // A workout in progress is resumed from the bar below.
                  onStart: active == null && r.items.isNotEmpty
                      ? () => startWorkout(context, routineId: r.row.id)
                      : null,
                ),
              ),
            const SizedBox(height: TwSpace.s),
            if (routines.isEmpty) ...[
              FilledButton(
                onPressed: () => _create(context),
                child: Text(t.newRoutine),
              ),
              const SizedBox(height: TwSpace.s),
              OutlinedButton(
                onPressed: () => chooseTemplate(context),
                child: Text(t.readyRoutines),
              ),
            ] else
              OutlinedButton(
                onPressed: () => _create(context),
                child: Text(t.newRoutine),
              ),
            const SizedBox(height: TwSpace.s),
            if (active == null) ...[
              OutlinedButton(
                onPressed: () => startWorkout(context),
                child: Text(t.startEmpty),
              ),
              const SizedBox(height: TwSpace.s),
            ],
            if (routines.isNotEmpty)
              TextButton(
                onPressed: () => chooseTemplate(context),
                child: Text(t.readyRoutines),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ExercisesPage()),
              ),
              child: Text(t.exercises),
            ),
          ],
        );
      },
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final RoutineView routine;
  final VoidCallback? onStart;
  const _RoutineCard({required this.routine, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openRoutine(context, routine.row.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(routine.row.name, style: text.titleMedium),
                    const SizedBox(height: TwSpace.xs),
                    Text(
                      routine.items.isEmpty
                          ? t.routineEmpty
                          : [
                              for (final i in routine.items)
                                i.exercise.name(context.language),
                            ].join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    Text(
                      routine.lastDone == null
                          ? t.neverDone
                          : t.lastDone(
                              DateFormat.MMMEd(locale)
                                  .format(routine.lastDone!),
                            ),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onStart != null) ...[
                const SizedBox(width: TwSpace.s),
                FilledButton(onPressed: onStart, child: Text(t.start)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
