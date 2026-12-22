import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/exercise_catalog.dart';
import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../services/training_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../widgets/category_chips.dart';
import '../widgets/exercise_picture.dart';
import '../widgets/live_data.dart';
import 'exercise_edit_page.dart';

/// Lets the user choose an exercise, from the built-in list too.
Future<ExerciseRow?> pickExercise(BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<ExerciseRow>(
        builder: (_) => const ExercisesPage(picking: true),
      ),
    );

/// The user's exercises and the built-in list behind one search field.
class ExercisesPage extends StatefulWidget {
  /// Tapping an exercise returns it, instead of opening it.
  final bool picking;
  const ExercisesPage({super.key, this.picking = false});

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  final _search = TextEditingController();

  /// Narrows the lists; null shows all.
  MuscleGroup? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(ExerciseRow exercise, {bool isNew = false}) async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<ExerciseRow>(
        builder: (_) => ExerciseEditPage(exercise: exercise, isNew: isNew),
      ),
    );
    if (isNew && saved != null && widget.picking && mounted) {
      Navigator.pop(context, saved);
    }
  }

  Future<void> _fromCatalog(CatalogExercise c) async {
    ExerciseRow? row;
    await context.change(() async {
      row = await context.training.addFromCatalog(c);
    });
    if (row == null || !mounted) return;
    if (widget.picking) Navigator.pop(context, row);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final language = context.language;
    return Scaffold(
      appBar: AppBar(title: Text(widget.picking ? t.addExercise : t.exercises)),
      body: LiveData<(List<ExerciseRow>, List<ExerciseRow>)>(
        load: (repo) async =>
            (await repo.exercises(), await repo.exercises(archived: true)),
        builder: (context, data) {
          final (own, archived) = data;
          final query = _search.text.trim();
          final category = _category;
          bool matches(ExerciseRow e, MuscleGroup? only) =>
              (only == null || e.muscleGroup == only) &&
              (query.isEmpty ||
                  [
                    e.nameEn,
                    e.nameSr,
                  ].nonNulls.any((n) => matchesSearch(n, query)) ||
                  exerciseCatalog.any(
                    (c) => c.id == e.catalogId && c.matches(query),
                  ));
          int byName(String a, String b) =>
              searchKey(a).compareTo(searchKey(b));
          final ownIds = own.map((e) => e.catalogId).toSet();
          List<ExerciseRow> mineIn(MuscleGroup? only) =>
              own.where((e) => matches(e, only)).toList()
                ..sort((a, b) => byName(a.name(language), b.name(language)));
          List<CatalogExercise> listIn(MuscleGroup? only) =>
              exerciseCatalog
                  .where(
                    (c) =>
                        !ownIds.contains(c.id) &&
                        (only == null || c.muscle == only) &&
                        (query.isEmpty || c.matches(query)),
                  )
                  .toList()
                ..sort(
                  (a, b) => language == 'sr'
                      ? byName(a.sr, b.sr)
                      : byName(a.en, b.en),
                );
          final mine = mineIn(category);
          final list = listIn(category);
          // Nothing here, but the search finds something in other categories.
          final elsewhere =
              category != null &&
              query.isNotEmpty &&
              mine.isEmpty &&
              list.isEmpty &&
              (mineIn(null).isNotEmpty || listIn(null).isNotEmpty);
          final hidden = archived.where((e) => matches(e, category)).toList();
          final known =
              CatalogExercise.byName(query) != null ||
              own.any(
                (e) => [
                  e.nameEn,
                  e.nameSr,
                ].nonNulls.any((n) => searchKey(n) == searchKey(query)),
              );
          return ListView(
            padding: const EdgeInsets.all(12),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              TextField(
                controller: _search,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: category == null
                      ? t.searchExercises
                      : t.searchInCategory(t.muscle(category)),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              CategoryChips<MuscleGroup>(
                categories: MuscleGroup.values,
                selected: category,
                label: t.muscle,
                onChanged: (c) => setState(() => _category = c),
              ),
              if (elsewhere)
                SearchInAll(onTap: () => setState(() => _category = null)),
              if (!known)
                ListTile(
                  leading: const Icon(Icons.add, color: TwColors.accent),
                  title: Text(
                    query.isEmpty ? t.newExercise : t.createExercise(query),
                    style: const TextStyle(color: TwColors.accent),
                  ),
                  onTap: () => _open(
                    context.training
                        .newExercise(query, language)
                        .copyWith(muscleGroup: category ?? MuscleGroup.chest),
                    isNew: true,
                  ),
                ),
              if (mine.isNotEmpty) _Header(t.myExercises),
              for (final e in mine)
                ListTile(
                  leading: ExercisePictureView(catalogId: e.catalogId),
                  title: Text(e.name(language)),
                  subtitle: Text(t.muscle(e.muscleGroup)),
                  trailing: widget.picking
                      ? IconButton(
                          tooltip: t.editExercise,
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          color: TwColors.textMuted,
                          onPressed: () => _open(e),
                        )
                      : const Icon(
                          Icons.chevron_right,
                          color: TwColors.textMuted,
                        ),
                  onTap: () =>
                      widget.picking ? Navigator.pop(context, e) : _open(e),
                ),
              if (list.isNotEmpty) _Header(t.builtInExercises),
              for (final c in list)
                ListTile(
                  leading: ExercisePictureView(catalogId: c.id),
                  title: Text(language == 'sr' ? c.sr : c.en),
                  subtitle: Text(t.muscle(c.muscle)),
                  trailing: widget.picking
                      ? null
                      : const Icon(Icons.add, color: TwColors.accent),
                  onTap: () => _fromCatalog(c),
                ),
              if (!widget.picking && hidden.isNotEmpty) ...[
                _Header(t.archivedExercises),
                for (final e in hidden)
                  ListTile(
                    title: Text(
                      e.name(language),
                      style: const TextStyle(color: TwColors.textMuted),
                    ),
                    onTap: () => _open(e),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(TwSpace.m, TwSpace.m, 0, TwSpace.xs),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}
