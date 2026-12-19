import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/labels.dart';
import '../widgets/choices.dart';
import '../widgets/live_data.dart';

/// Shows the summary of the workout in progress. True when it was saved or
/// discarded.
Future<bool> showFinishSheet(BuildContext context, WorkoutView view) async {
  final summary = await context.training.finishSummary(view.row.id);
  if (!context.mounted) return false;
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        // Dragging it away would skip saving what was written.
        enableDrag: false,
        builder: (_) => _FinishSheet(view: view, summary: summary),
      ) ??
      false;
}

class _FinishSheet extends StatefulWidget {
  final WorkoutView view;
  final FinishSummary summary;
  const _FinishSheet({required this.view, required this.summary});

  @override
  State<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<_FinishSheet> {
  late int? _feeling = widget.view.row.feeling;
  late final _note = TextEditingController(text: widget.view.row.note);
  bool _updateRoutine = false, _saving = false;

  String get _id => widget.view.row.id;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final repo = context.training;
    final saved = await context.change(() async {
      await repo.setWorkoutNote(
        _id,
        feeling: _feeling,
        note: _note.text.trim(),
      );
      await repo.finishWorkout(_id, updateRoutine: _updateRoutine);
    });
    if (!mounted) return;
    if (saved) return Navigator.pop(context, true);
    setState(() => _saving = false);
  }

  /// Keeps what was written when the user goes on training.
  Future<void> _keep() async {
    final note = _note.text.trim();
    final row = widget.view.row;
    if (note != row.note || _feeling != row.feeling) {
      await context.change(
        () =>
            context.training.setWorkoutNote(_id, feeling: _feeling, note: note),
      );
    }
    if (mounted) Navigator.pop(context, false);
  }

  Future<void> _discard() async {
    final t = AppLocalizations.of(context);
    if (widget.view.doneSets > 0 &&
        !await confirm(
          context,
          title: t.discardTitle,
          body: t.discardBody,
          action: t.discardWorkout,
        )) {
      return;
    }
    if (!mounted) return;
    final done = await context.change(
      () => context.training.deleteWorkout(_id),
    );
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final view = widget.view, summary = widget.summary;
    final empty = view.doneSets == 0;
    final open = view.allSets - view.doneSets;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(child: Text(value, style: text.titleLarge)),
          Text(label, style: text.bodySmall),
        ],
      ),
    );
    const gap = SizedBox(height: TwSpace.m);
    final sheet = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                empty
                    ? t.nothingLogged
                    : t.finishTitle(view.routineName ?? t.workout),
                style: text.headlineSmall,
              ),
              gap,
              if (empty)
                Text(t.nothingLoggedBody)
              else ...[
                Row(
                  children: [
                    stat(t.length(summary.duration), t.duration),
                    stat('${summary.sets}', t.setsLabel),
                    stat('${t.whole(summary.volume)} ${t.kg}', t.volume),
                  ],
                ),
                if (open > 0) ...[
                  const SizedBox(height: TwSpace.s),
                  Text(t.openSetsDropped(open), style: text.bodySmall),
                ],
                for (final (exercise, record) in summary.records) ...[
                  gap,
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        color: TwColors.positive,
                      ),
                      const SizedBox(width: TwSpace.s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${t.newRecord}: '
                              '${exercise.name(context.language)}',
                              style: text.labelLarge?.copyWith(
                                color: TwColors.positive,
                              ),
                            ),
                            Text(t.record(record), style: text.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                gap,
                Text(t.howItFelt, style: text.bodySmall),
                const SizedBox(height: TwSpace.s),
                FeelingPicker(
                  value: _feeling,
                  onChanged: (v) => setState(() => _feeling = v),
                ),
                gap,
                Text(t.description, style: text.bodySmall),
                const SizedBox(height: TwSpace.s),
                TextField(
                  controller: _note,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: t.descriptionHint),
                ),
                if (summary.routineChanged)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(t.updateRoutine),
                    value: _updateRoutine,
                    onChanged: (v) => setState(() => _updateRoutine = v!),
                  ),
                gap,
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(t.saveWorkout),
                ),
              ],
              const SizedBox(height: TwSpace.s),
              TextButton(
                onPressed: _saving ? null : _keep,
                child: Text(t.keepTraining),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: TwColors.negative),
                onPressed: _saving ? null : _discard,
                child: Text(t.discardWorkout),
              ),
            ],
          ),
        ),
      ),
    );
    // Back and a tap outside keep training too, with the text stored.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_saving) _keep();
      },
      child: sheet,
    );
  }
}

/// Rating and text for one exercise or a past workout.
class NoteSheet extends StatefulWidget {
  final String title;
  final int? feeling;
  final String note;
  final Future<bool> Function(int? feeling, String note) onSave;
  const NoteSheet({
    super.key,
    required this.title,
    required this.feeling,
    required this.note,
    required this.onSave,
  });

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late int? _feeling = widget.feeling;
  late final _note = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: text.titleLarge),
              const SizedBox(height: TwSpace.m),
              Text(t.howItFelt, style: text.bodySmall),
              const SizedBox(height: TwSpace.s),
              FeelingPicker(
                value: _feeling,
                onChanged: (v) => setState(() => _feeling = v),
              ),
              const SizedBox(height: TwSpace.m),
              Text(t.description, style: text.bodySmall),
              const SizedBox(height: TwSpace.s),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: TwSpace.m),
              FilledButton(
                onPressed: () async {
                  final saved = await widget.onSave(
                    _feeling,
                    _note.text.trim(),
                  );
                  if (saved && context.mounted) Navigator.pop(context);
                },
                child: Text(t.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
