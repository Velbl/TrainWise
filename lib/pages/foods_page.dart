import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/database.dart';
import '../data/food_catalog.dart';
import '../l10n/app_localizations.dart';
import '../models/food.dart';
import '../providers/app_state.dart';
import '../services/food_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../widgets/category_chips.dart';
import '../widgets/food_widgets.dart';
import '../widgets/live_data.dart';

/// All foods and meals, to log on [day].
Future<void> openFoods(BuildContext context, DateTime day) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => FoodsPage(day: day)));

String _foodTitle(BuildContext context, FoodView food) {
  final t = AppLocalizations.of(context);
  return [
    food.name(context.language),
    if (food.row.state case final state?) '(${t.foodState(state)})',
  ].join(' ');
}

Future<void> _editFood(BuildContext context, FoodView food) => Navigator.of(
  context,
).push(MaterialPageRoute<FoodView>(builder: (_) => FoodEditPage(food: food)));

/// Logs the usual portion and offers undo.
Future<bool> _logUsual(
  BuildContext context,
  DateTime day,
  String name,
  Future<String> Function() log,
) async {
  final t = AppLocalizations.of(context);
  final food = context.food;
  String? id;
  await context.change(() async => id = await log());
  if (id == null) return false;
  if (context.mounted) {
    context.showUndo(
      t.logged(name),
      () => food.setEntriesDeleted([id!], deleted: true),
    );
  }
  return true;
}

/// A food or meal of the user: tap logs the usual portion, holding or the
/// button at the end asks for another amount.
class ChoiceTile extends StatelessWidget {
  final Object choice;
  final DateTime day;
  final bool macros;
  final EdgeInsets? padding;

  /// After it was logged.
  final VoidCallback? onLogged;
  const ChoiceTile({
    super.key,
    required this.choice,
    required this.day,
    required this.macros,
    this.padding,
    this.onLogged,
  });

  Future<void> _log(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final food = context.food;
    final language = context.language;
    final (name, log) = switch (choice) {
      final FoodView f => (
        '${f.name(language)} ${t.amount(f.row.usualAmount, f.row.unit)}',
        () => food.logFood(f, day, language),
      ),
      final MealView m => (m.row.name, () => food.logMeal(m, day)),
      _ => throw ArgumentError.value(choice),
    };
    final done = await _logUsual(context, day, name, log);
    if (done) onLogged?.call();
  }

  Future<void> _more(BuildContext context) async {
    final food = context.food;
    final language = context.language;
    switch (choice) {
      case final FoodView f:
        final saved = await askAmount(
          context,
          title: _foodTitle(context, f),
          units: f.units,
          usual: (unit) => unit == f.row.unit
              ? f.row.usualAmount
              : (f.row.usualAmount / f.row.pieceGrams!)
                    .clamp(1, 99)
                    .roundToDouble(),
          nutrition: f.nutrition,
          macros: macros,
          onSave: (amount, unit) =>
              food.logFood(f, day, language, amount: amount, unit: unit),
          onEdit: () => _editFood(context, f),
        );
        if (saved) onLogged?.call();
      case final MealView m:
        await Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => MealEditPage(meal: m)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (title, subtitle) = switch (choice) {
      final FoodView f => (
        f.name(context.language),
        [
          t.amount(f.row.usualAmount, f.row.unit),
          if (f.row.state case final state?) t.foodState(state),
          nutritionText(
            t,
            f.nutrition(f.row.usualAmount, f.row.unit),
            macros: macros,
          ),
        ],
      ),
      final MealView m => (
        m.row.name,
        [t.meal, nutritionText(t, m.total, macros: macros)],
      ),
      _ => ('', <String>[]),
    };
    return ListTile(
      contentPadding: padding,
      visualDensity: VisualDensity.compact,
      title: Text(title),
      subtitle: Text(subtitle.join(' · ')),
      onTap: () => _log(context),
      onLongPress: () => _more(context),
      trailing: IconButton(
        tooltip: choice is MealView ? t.editMeal : t.otherAmount,
        color: TwColors.textMuted,
        icon: Icon(
          choice is MealView ? Icons.edit_outlined : Icons.dialpad,
          size: 20,
        ),
        onPressed: () => _more(context),
      ),
    );
  }
}

/// Search over the user's foods, meals and the built-in list. With [day] a
/// tap logs the usual portion; without it, the tapped food is returned.
class FoodsPage extends StatefulWidget {
  final DateTime? day;
  const FoodsPage({super.key, this.day});

  @override
  State<FoodsPage> createState() => _FoodsPageState();
}

class _FoodsPageState extends State<FoodsPage> {
  final _search = TextEditingController();

  /// Narrows the lists; null shows all.
  FoodCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _builtIn(CatalogFood c) async {
    final food = context.food;
    final language = context.language;
    final t = AppLocalizations.of(context);
    FoodView? added;
    await context.change(
      () async => added = await food.addFromCatalog(c, language),
    );
    if (added == null || !mounted) return;
    final day = widget.day;
    if (day == null) {
      Navigator.pop(context, added);
      return;
    }
    final logged = await _logUsual(
      context,
      day,
      '${c.name(language)} ${t.amount(added!.row.usualAmount, added!.row.unit)}',
      () => food.logFood(added!, day, language),
    );
    if (logged && mounted) Navigator.pop(context);
  }

  Future<void> _create(String name) async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<FoodView>(
        builder: (_) =>
            FoodEditPage(food: FoodView(context.food.newFood(name), null)),
      ),
    );
    if (saved != null && widget.day == null && mounted) {
      Navigator.pop(context, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final food = context.food;
    final language = context.language;
    final macros = context.select<AppState, bool>((s) => s.macros);
    final day = widget.day;
    Widget header(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(TwSpace.m, TwSpace.m, 0, TwSpace.xs),
      child: Text(label, style: text.bodySmall),
    );
    return Scaffold(
      appBar: AppBar(title: Text(day == null ? t.chooseFood : t.addFood)),
      body: LiveData<(List<Object>, List<FoodView>, List<CatalogFood>)>(
        load: (_) async => (
          await food.choices(),
          await food.foods(archived: true),
          await loadFoodCatalog(),
        ),
        builder: (context, data) {
          final (choices, archived, catalog) = data;
          final query = _search.text.trim();
          final category = _category;
          FoodCategory categoryOf(Object c) => switch (c) {
            MealView() => FoodCategory.meals,
            final FoodView f => f.catalog?.category ?? FoodCategory.other,
            _ => FoodCategory.other,
          };
          bool matches(Object c) => switch (c) {
            final FoodView f => f.matches(query),
            final MealView m => matchesSearch(m.row.name, query),
            _ => false,
          };
          final own = {
            for (final c in choices)
              if (c is FoodView) c.row.fdcId,
          };
          List<Object> mineIn(FoodCategory? only) => [
            for (final c in choices)
              if ((day != null || c is FoodView) &&
                  (only == null || categoryOf(c) == only) &&
                  (query.isEmpty || matches(c)))
                c,
          ];
          List<CatalogFood> builtInIn(FoodCategory? only) => [
            for (final c in catalog)
              if (!own.contains(c.fdcId) &&
                  (only == null || c.category == only) &&
                  (query.isEmpty || c.matches(query)))
                c,
          ];
          final mine = mineIn(category);
          final builtIn = builtInIn(category);
          final hidden = [
            for (final f in archived)
              if ((category == null || categoryOf(f) == category) &&
                  (query.isEmpty || f.matches(query)))
                f,
          ];
          // Nothing here, but the search finds something in other categories.
          final elsewhere =
              category != null &&
              query.isNotEmpty &&
              mine.isEmpty &&
              builtIn.isEmpty &&
              (mineIn(null).isNotEmpty || builtInIn(null).isNotEmpty);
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
                      : t.searchInCategory(t.foodCategory(category)),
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
              CategoryChips<FoodCategory>(
                categories: [
                  for (final c in FoodCategory.values)
                    if (day != null || c != FoodCategory.meals) c,
                ],
                selected: category,
                label: t.foodCategory,
                onChanged: (c) => setState(() => _category = c),
              ),
              if (elsewhere)
                SearchInAll(onTap: () => setState(() => _category = null)),
              ListTile(
                leading: const Icon(Icons.add, color: TwColors.accent),
                title: Text(
                  query.isEmpty ? t.newFood : t.createExercise(query),
                  style: const TextStyle(color: TwColors.accent),
                ),
                onTap: () => _create(query),
              ),
              if (day != null)
                ListTile(
                  leading: const Icon(
                    Icons.restaurant_menu,
                    color: TwColors.accent,
                  ),
                  title: Text(
                    t.newMeal,
                    style: const TextStyle(color: TwColors.accent),
                  ),
                  subtitle: Text(t.newMealBody),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MealEditPage(),
                    ),
                  ),
                ),
              if (mine.isNotEmpty) header(t.myFoods),
              for (final c in mine)
                if (day != null)
                  ChoiceTile(
                    choice: c,
                    day: day,
                    macros: macros,
                    onLogged: () => Navigator.maybePop(context),
                  )
                else if (c is FoodView)
                  ListTile(
                    title: Text(_foodTitle(context, c)),
                    onTap: () => Navigator.pop(context, c),
                  ),
              if (builtIn.isNotEmpty) header(t.builtInFoods),
              for (final c in builtIn)
                ListTile(
                  title: Text(c.name(language)),
                  subtitle: Text(
                    [
                      t.foodState(c.state),
                      '100 g',
                      nutritionText(t, c.per100, macros: macros),
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.add, color: TwColors.accent),
                  onTap: () => _builtIn(c),
                ),
              if (day != null && hidden.isNotEmpty) ...[
                header(t.archivedFoods),
                for (final f in hidden)
                  ListTile(
                    title: Text(
                      _foodTitle(context, f),
                      style: const TextStyle(color: TwColors.textMuted),
                    ),
                    onTap: () => _editFood(context, f),
                  ),
              ],
              Padding(
                padding: const EdgeInsets.all(TwSpace.m),
                child: Text(t.foodSource, style: text.bodySmall),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Creates or changes one food. Returns it when saved.
class FoodEditPage extends StatefulWidget {
  final FoodView food;
  const FoodEditPage({super.key, required this.food});

  @override
  State<FoodEditPage> createState() => _FoodEditPageState();
}

class _FoodEditPageState extends State<FoodEditPage> {
  final _form = GlobalKey<FormState>();
  late final FoodRow _f = widget.food.row;
  late final bool _isNew = _f.updatedAt == 0;
  late final _shownName = widget.food.name(context.language);
  late final _name = TextEditingController(text: _shownName);
  late final _base = _field(_f.baseAmount);
  late final _protein = _field(_isNew ? null : _f.protein);
  late final _kcal = _field(_isNew ? null : _f.kcal);
  late final _carbs = _field(_f.carbs);
  late final _fat = _field(_f.fat);
  late final _usual = _field(_f.usualAmount);
  late final _piece = _field(_f.pieceGrams);
  late FoodUnit _unit = _f.unit;
  late FoodState? _state = _f.state;

  TextEditingController _field(double? value) => TextEditingController(
    text: value == null ? '' : formatNumber(value, context.language),
  );

  @override
  void dispose() {
    for (final c in [
      _name,
      _base,
      _protein,
      _kcal,
      _carbs,
      _fat,
      _usual,
      _piece,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _setUnit(FoodUnit unit) => setState(() {
    final standard = unit == FoodUnit.piece ? '1' : '100';
    if ((unit == FoodUnit.piece) != (_unit == FoodUnit.piece)) {
      _base.text = standard;
      _usual.text = standard;
    }
    _unit = unit;
  });

  Future<void> _save({bool? archived}) async {
    if (!_form.currentState!.validate()) return;
    final typed = _name.text.trim();
    final row = _f.copyWith(
      // An unchanged name keeps following the language.
      name: typed == _shownName && !_isNew ? _f.name : typed,
      state: Value(_state),
      unit: _unit,
      baseAmount: parseNumber(_base.text),
      usualAmount: parseNumber(_usual.text),
      pieceGrams: Value(_unit == FoodUnit.g ? parseNumber(_piece.text) : null),
      protein: parseNumber(_protein.text),
      kcal: parseNumber(_kcal.text),
      carbs: Value(parseNumber(_carbs.text)),
      fat: Value(parseNumber(_fat.text)),
      archived: archived,
    );
    final saved = await context.change(() => context.food.saveFood(row));
    if (saved && mounted) {
      Navigator.pop(context, FoodView(row, widget.food.catalog));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final macros = context.select<AppState, bool>((s) => s.macros);
    const gap = SizedBox(height: TwSpace.m);
    const space = SizedBox(width: TwSpace.s);
    final unit = t.unit(_unit);
    Widget number(
      TextEditingController c,
      String label,
      String unit, {
      double min = 0,
      double max = 9999,
      bool required = false,
    }) => Expanded(
      child: NumberField(
        controller: c,
        label: label,
        unit: unit,
        min: min,
        max: max,
        required: required,
        onChanged: () => setState(() {}),
      ),
    );
    final typed = Nutrition(
      protein: parseNumber(_protein.text),
      kcal: parseNumber(_kcal.text),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? t.newFood : t.editFood),
        actions: [
          if (!_isNew)
            TextButton(
              onPressed: () => _save(archived: !_f.archived),
              child: Text(_f.archived ? t.unarchive : t.archive),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(TwSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: t.foodName),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? t.nameNeeded : null,
              ),
              gap,
              Wrap(
                spacing: TwSpace.s,
                children: [
                  for (final s in FoodState.values)
                    ChoiceChip(
                      label: Text(t.foodState(s)),
                      selected: _state == s,
                      onSelected: (on) =>
                          setState(() => _state = on ? s : null),
                    ),
                ],
              ),
              gap,
              // Fixed once saved: amounts in meals are in this unit.
              if (_isNew) ...[
                SegmentedButton<FoodUnit>(
                  showSelectedIcon: false,
                  segments: [
                    for (final u in FoodUnit.values)
                      ButtonSegment(value: u, label: Text(t.unitName(u))),
                  ],
                  selected: {_unit},
                  onSelectionChanged: (s) => _setUnit(s.first),
                ),
                gap,
              ],
              Row(
                children: [
                  number(_base, t.valuesPer, unit, min: 0.1, required: true),
                ],
              ),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  number(_protein, t.protein, 'g', max: 1000, required: true),
                  space,
                  number(_kcal, t.kcal, 'kcal', required: true),
                ],
              ),
              if (macros) ...[
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    number(_carbs, t.carbs, 'g', max: 1000),
                    space,
                    number(_fat, t.fat, 'g', max: 1000),
                  ],
                ),
              ],
              if (typed.isImplausible)
                FormNote(t.proteinImplausible, color: TwColors.warning),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  number(
                    _usual,
                    t.usualPortion,
                    unit,
                    min: 0.1,
                    required: true,
                  ),
                  if (_unit == FoodUnit.g) ...[
                    space,
                    number(_piece, t.pieceWeight, 'g', min: 0.1),
                  ],
                ],
              ),
              const SizedBox(height: TwSpace.xs),
              Text(t.pastDaysStay, style: text.bodySmall),
              const SizedBox(height: TwSpace.l),
              FilledButton(onPressed: _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Several foods with amounts, logged together as one entry.
class MealEditPage extends StatefulWidget {
  final MealView? meal;
  const MealEditPage({super.key, this.meal});

  @override
  State<MealEditPage> createState() => _MealEditPageState();
}

class _MealEditPageState extends State<MealEditPage> {
  late final _name = TextEditingController(text: widget.meal?.row.name);
  late final List<(FoodView, double)> _items = [...?widget.meal?.items];
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Sets the amount of a new food, or of the one at [index].
  Future<void> _amount(FoodView food, {int? index}) => askAmount(
    context,
    title: _foodTitle(context, food),
    units: [food.row.unit],
    usual: (_) => index == null ? food.row.usualAmount : _items[index].$2,
    nutrition: food.nutrition,
    macros: context.read<AppState>().macros,
    onSave: (amount, _) async => setState(() {
      _problem = null;
      if (index == null) {
        _items.add((food, amount));
      } else {
        _items[index] = (food, amount);
      }
    }),
  );

  Future<void> _add() async {
    final food = await Navigator.of(context)
        .push(MaterialPageRoute<FoodView>(builder: (_) => const FoodsPage()));
    if (food != null && mounted) await _amount(food);
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty || _items.isEmpty) {
      setState(() => _problem = name.isEmpty ? t.nameNeeded : t.mealEmpty);
      return;
    }
    final saved = await context.change(
      () => context.food.saveMeal(
        id: widget.meal?.row.id,
        name: name,
        items: [for (final (f, amount) in _items) (f.row.id, amount)],
      ),
    );
    if (saved && mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final food = context.food;
    final id = widget.meal!.row.id;
    final done = await context.change(
      () => food.setMealDeleted(id, deleted: true),
    );
    if (!done || !mounted) return;
    context.showUndo(
      t.mealDeleted,
      () => food.setMealDeleted(id, deleted: false),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final macros = context.select<AppState, bool>((s) => s.macros);
    Nutrition of((FoodView, double) i) => i.$1.nutrition(i.$2, i.$1.row.unit);
    final total = _items.fold(Nutrition.none, (sum, i) => sum + of(i));
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal == null ? t.newMeal : t.editMeal),
        actions: [
          if (widget.meal != null)
            IconButton(
              tooltip: t.deleteMeal,
              icon: const Icon(Icons.delete_outline),
              color: TwColors.negative,
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(TwSpace.m),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: t.mealName),
          ),
          const SizedBox(height: TwSpace.s),
          for (final (i, item) in _items.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_foodTitle(context, item.$1)),
              subtitle: Text(
                '${t.amount(item.$2, item.$1.row.unit)} · '
                '${nutritionText(t, of(item), macros: macros)}',
              ),
              onTap: () => _amount(item.$1, index: i),
              trailing: IconButton(
                tooltip: t.delete,
                color: TwColors.textMuted,
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => setState(() => _items.removeAt(i)),
              ),
            ),
          const SizedBox(height: TwSpace.s),
          OutlinedButton(onPressed: _add, child: Text(t.addFood)),
          if (_items.isNotEmpty) ...[
            const SizedBox(height: TwSpace.m),
            Text(
              nutritionText(t, total, macros: macros),
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          ],
          if (_problem case final problem?)
            FormNote(problem, color: TwColors.negative),
          const SizedBox(height: TwSpace.l),
          FilledButton(onPressed: _save, child: Text(t.save)),
        ],
      ),
    );
  }
}
