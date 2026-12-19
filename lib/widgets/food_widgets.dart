import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/food.dart';
import '../services/food_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import 'live_data.dart';
import 'set_dock.dart';

/// Today's amount against a daily target: protein to reach, or kcal to land
/// near. Being under or over is shown neutrally, not as an error.
class TargetRing extends StatelessWidget {
  final bool isKcal;
  final double? value, target;
  final VoidCallback onTap;
  const TargetRing({
    super.key,
    required this.isKcal,
    required this.value,
    required this.target,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final now = value ?? 0;
    final goal = target;
    final reached =
        goal != null && (isKcal ? isNearKcal(now, goal) : now >= goal);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 52,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: goal == null ? 0 : (now / goal).clamp(0, 1),
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        color: TwColors.food,
                        backgroundColor: TwColors.surfaceHigh,
                      ),
                      if (reached)
                        const Icon(Icons.check, color: TwColors.positive),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isKcal ? t.kcal : t.protein, style: text.bodySmall),
                    FittedBox(
                      child: Text(
                        isKcal ? t.whole(now) : '${t.whole(now)} g',
                        style: text.titleMedium,
                      ),
                    ),
                    Text(
                      goal == null
                          ? t.setTarget
                          : isKcal
                          ? t.nearTarget(t.whole(goal))
                          : t.ofTarget('${t.whole(goal)} g'),
                      style: text.bodySmall?.copyWith(
                        color: goal == null ? TwColors.accent : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "23 g protein · 248 kcal", with carbs and fat when [macros] is on.
String nutritionText(AppLocalizations t, Nutrition n, {required bool macros}) =>
    [
      if (n.protein case final v?) t.proteinAmount(t.rounded(v)),
      if (n.kcal case final v?) t.kcalAmount(t.whole(v)),
      if (macros) ...[
        if (n.carbs case final v?) t.carbsAmount(t.rounded(v)),
        if (n.fat case final v?) t.fatAmount(t.rounded(v)),
      ],
    ].join(' · ');

/// A typed amount with the values it gives, on the in-app number pad.
/// Returns whether it was saved.
Future<bool> askAmount(
  BuildContext context, {
  required String title,
  required List<FoodUnit> units,
  required double Function(FoodUnit) usual,
  required Nutrition Function(double, FoodUnit) nutrition,
  required bool macros,
  required Future<void> Function(double, FoodUnit) onSave,
  VoidCallback? onEdit,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AmountSheet(
        title: title,
        units: units,
        usual: usual,
        nutrition: nutrition,
        macros: macros,
        onSave: onSave,
        onEdit: onEdit,
      ),
    ) ??
    false;

class _AmountSheet extends StatefulWidget {
  final String title;
  final List<FoodUnit> units;
  final double Function(FoodUnit) usual;
  final Nutrition Function(double, FoodUnit) nutrition;
  final bool macros;
  final Future<void> Function(double, FoodUnit) onSave;
  final VoidCallback? onEdit;
  const _AmountSheet({
    required this.title,
    required this.units,
    required this.usual,
    required this.nutrition,
    required this.macros,
    required this.onSave,
    required this.onEdit,
  });

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late FoodUnit _unit = widget.units.first;
  String _buffer = '';
  bool _saving = false;

  double get _amount =>
      _buffer.isEmpty ? widget.usual(_unit) : parseNumber(_buffer) ?? 0;

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    final saved = await context.change(() => widget.onSave(_amount, _unit));
    _saving = false;
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(TwSpace.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text(widget.title, style: text.titleMedium)),
                if (widget.onEdit case final edit?)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      edit();
                    },
                    child: Text(t.editFood),
                  ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _buffer.isEmpty
                      ? t.number(_amount)
                      : t.localeName.startsWith('sr')
                      ? _buffer.replaceAll('.', ',')
                      : _buffer,
                  style: text.displaySmall?.copyWith(
                    color: _buffer.isEmpty ? TwColors.textMuted : null,
                  ),
                ),
                const SizedBox(width: TwSpace.xs),
                Text(t.unit(_unit), style: text.bodySmall),
              ],
            ),
            Text(
              nutritionText(
                t,
                widget.nutrition(_amount, _unit),
                macros: widget.macros,
              ),
              style: text.bodySmall,
            ),
            const SizedBox(height: TwSpace.s),
            if (widget.units.length > 1) ...[
              SegmentedButton<FoodUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final u in widget.units)
                    ButtonSegment(value: u, label: Text(t.unitName(u))),
                ],
                selected: {_unit},
                onSelectionChanged: (s) => setState(() {
                  _unit = s.first;
                  _buffer = '';
                }),
              ),
              const SizedBox(height: TwSpace.s),
            ],
            Numpad(
              decimals: true,
              onKey: (key) => setState(
                () => _buffer = applyNumpadKey(_buffer, key, decimals: true),
              ),
              onClose: () => Navigator.pop(context),
              onLog: _amount > 0 ? _save : null,
              logLabel: t.save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for protein and/or kcal, for a new entry or to change [entry].
Future<void> askNutrition(
  BuildContext context, {
  EntryView? entry,
  required bool macros,
  required Future<void> Function(String name, Nutrition) onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) =>
      _NutritionSheet(entry: entry?.row, macros: macros, onSave: onSave),
);

class _NutritionSheet extends StatefulWidget {
  final FoodLogRow? entry;
  final bool macros;
  final Future<void> Function(String, Nutrition) onSave;
  const _NutritionSheet({
    required this.entry,
    required this.macros,
    required this.onSave,
  });

  @override
  State<_NutritionSheet> createState() => _NutritionSheetState();
}

class _NutritionSheetState extends State<_NutritionSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.entry?.name);
  late final _protein = _field(widget.entry?.protein);
  late final _kcal = _field(widget.entry?.kcal);
  late final _carbs = _field(widget.entry?.carbs);
  late final _fat = _field(widget.entry?.fat);
  bool _empty = false, _saving = false;

  TextEditingController _field(double? value) => TextEditingController(
    text: value == null ? '' : formatNumber(value, context.language),
  );

  @override
  void dispose() {
    for (final c in [_name, _protein, _kcal, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Nutrition get _value => Nutrition(
    protein: parseNumber(_protein.text),
    kcal: parseNumber(_kcal.text),
    carbs: parseNumber(_carbs.text),
    fat: parseNumber(_fat.text),
  );

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final value = _value;
    if (value.protein == null && value.kcal == null) {
      setState(() => _empty = true);
      return;
    }
    _saving = true;
    final name = _name.text.trim();
    final saved = await context.change(
      () => widget.onSave(
        name.isEmpty ? AppLocalizations.of(context).quickAdd : name,
        value,
      ),
    );
    _saving = false;
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget field(
      TextEditingController c,
      String label,
      String unit,
      double max, {
      bool focus = false,
    }) => Expanded(
      child: NumberField(
        controller: c,
        label: label,
        unit: unit,
        max: max,
        autofocus: focus,
        onChanged: () => setState(() => _empty = false),
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          TwSpace.m,
          TwSpace.m,
          TwSpace.m,
          TwSpace.m + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.entry == null ? t.quickAdd : t.editEntry,
                style: text.titleMedium,
              ),
              const SizedBox(height: TwSpace.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field(
                    _protein,
                    t.protein,
                    'g',
                    1000,
                    focus: widget.entry == null,
                  ),
                  const SizedBox(width: TwSpace.s),
                  field(_kcal, t.kcal, 'kcal', 20000),
                ],
              ),
              if (widget.macros) ...[
                const SizedBox(height: TwSpace.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    field(_carbs, t.carbs, 'g', 3000),
                    const SizedBox(width: TwSpace.s),
                    field(_fat, t.fat, 'g', 2000),
                  ],
                ),
              ],
              const SizedBox(height: TwSpace.m),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: t.nameOptional),
              ),
              if (_empty)
                FormNote(t.enterProteinOrKcal, color: TwColors.negative)
              else if (_value.isImplausible)
                FormNote(t.proteinImplausible, color: TwColors.warning),
              const SizedBox(height: TwSpace.m),
              FilledButton(onPressed: _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small remark under form fields.
class FormNote extends StatelessWidget {
  final String text;
  final Color color;
  const FormNote(this.text, {super.key, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: TwSpace.s),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
    ),
  );
}

/// A number from [min] to [max] with a comma or a dot; may be left empty
/// unless [required].
class NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label, unit;
  final double min, max;
  final bool required, autofocus;
  final VoidCallback? onChanged;
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.unit,
    this.min = 0,
    required this.max,
    this.required = false,
    this.autofocus = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        errorMaxLines: 2,
      ),
      onChanged: (_) => onChanged?.call(),
      validator: (v) {
        if ((v ?? '').trim().isEmpty && !required) return null;
        final value = parseNumber(v ?? '');
        return value == null || value < min || value > max
            ? t.valueBetween(t.number(min), t.number(max))
            : null;
      },
    );
  }
}
