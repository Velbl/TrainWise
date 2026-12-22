import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/exercise_pictures.dart';
import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../widgets/choices.dart';
import '../widgets/exercise_picture.dart';
import '../widgets/live_data.dart';

/// Creates or changes one exercise. Returns the saved row.
class ExerciseEditPage extends StatefulWidget {
  final ExerciseRow exercise;
  final bool isNew;
  const ExerciseEditPage({
    super.key,
    required this.exercise,
    this.isNew = false,
  });

  @override
  State<ExerciseEditPage> createState() => _ExerciseEditPageState();
}

class _ExerciseEditPageState extends State<ExerciseEditPage> {
  final _form = GlobalKey<FormState>();
  late final _e = widget.exercise;
  late final _en = TextEditingController(text: _e.nameEn);
  late final _sr = TextEditingController(text: _e.nameSr);
  late final _note = TextEditingController(text: _e.note);
  late final _step = TextEditingController(
    text: formatNumber(_e.weightStep, context.language),
  );
  late MuscleGroup _muscle = _e.muscleGroup;
  late ExerciseType _type = _e.type;
  late TrainingType _training = _e.defaultTrainingType;

  /// Changing the type of a used exercise would make its old sets unreadable.
  bool _used = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isNew) {
      context.training.isExerciseUsed(_e.id).then((used) {
        if (mounted) setState(() => _used = used);
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_en, _sr, _note, _step]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save({bool? archived}) async {
    if (!_form.currentState!.validate()) return;
    String? name(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final row = _e.copyWith(
      nameEn: Value(name(_en)),
      nameSr: Value(name(_sr)),
      muscleGroup: _muscle,
      type: _type,
      defaultTrainingType: _training,
      weightStep: parseNumber(_step.text),
      note: _note.text.trim(),
      archived: archived,
    );
    final saved = await context.change(
      () => context.training.saveExercise(row),
    );
    if (saved && mounted) Navigator.pop(context, row);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: TwSpace.m);
    Widget name(
      TextEditingController c,
      TextEditingController other,
      String l,
    ) => TextFormField(
      controller: c,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: l),
      validator: (_) => c.text.trim().isEmpty && other.text.trim().isEmpty
          ? t.nameNeeded
          : null,
    );
    final names = [
      name(_en, _sr, t.nameEnglish),
      name(_sr, _en, t.nameSerbian),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? t.newExercise : t.editExercise),
        actions: [
          if (!widget.isNew)
            TextButton(
              onPressed: () => _save(archived: !_e.archived),
              child: Text(_e.archived ? t.unarchive : t.archive),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(TwSpace.m),
          children: [
            if (ExercisePicture.of(_e.catalogId) case final picture?) ...[
              _PictureHeader(
                picture: picture,
                catalogId: _e.catalogId,
                description: t.exercisePictureOf(_e.name(context.language)),
                credit: t.pictureCredit(picture.author, picture.license),
              ),
              gap,
            ],
            for (final field
                in context.language == 'sr' ? names.reversed : names) ...[
              field,
              gap,
            ],
            Text(t.otherNameOptional, style: text.bodySmall),
            gap,
            DropdownButtonFormField<MuscleGroup>(
              isExpanded: true,
              initialValue: _muscle,
              decoration: InputDecoration(labelText: t.muscleGroup),
              items: [
                for (final m in MuscleGroup.values)
                  DropdownMenuItem(value: m, child: Text(t.muscle(m))),
              ],
              onChanged: (v) => _muscle = v!,
            ),
            gap,
            DropdownButtonFormField<ExerciseType>(
              isExpanded: true,
              initialValue: _type,
              decoration: InputDecoration(
                labelText: t.measuredIn,
                helperText: _used ? t.kindLocked : null,
                helperMaxLines: 2,
              ),
              items: [
                for (final k in ExerciseType.values)
                  DropdownMenuItem(value: k, child: Text(t.exerciseType(k))),
              ],
              onChanged: _used ? null : (v) => setState(() => _type = v!),
            ),
            gap,
            Text(t.usualTraining, style: text.bodySmall),
            const SizedBox(height: TwSpace.s),
            TrainingTypePicker(
              value: _training,
              onChanged: (v) => setState(() => _training = v),
            ),
            gap,
            if (_type != ExerciseType.time) ...[
              TextFormField(
                controller: _step,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: t.weightStep),
                validator: (v) {
                  final step = parseNumber(v ?? '');
                  return step == null || step <= 0 || step > 100
                      ? t.weightStepBad
                      : null;
                },
              ),
              gap,
            ],
            TextFormField(
              controller: _note,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: t.note),
            ),
            const SizedBox(height: TwSpace.l),
            FilledButton(onPressed: _save, child: Text(t.save)),
          ],
        ),
      ),
    );
  }
}

/// The larger picture with its credit, as the licenses require.
class _PictureHeader extends StatelessWidget {
  final ExercisePicture picture;
  final String? catalogId;
  final String description;
  final String credit;
  const _PictureHeader({
    required this.picture,
    required this.catalogId,
    required this.description,
    required this.credit,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExercisePictureView(
        catalogId: catalogId,
        size: 280,
        description: description,
      ),
      const SizedBox(height: TwSpace.s),
      Text(
        credit,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}
