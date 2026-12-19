import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/progress.dart';
import '../services/progress_repository.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';
import '../utils/progress.dart';
import '../widgets/live_data.dart';
import '../widgets/message_view.dart';
import '../widgets/set_dock.dart';
import '../widgets/trend_chart.dart';

/// Opens the form for one value of [metric]; [entry] is changed when given.
Future<void> logBody(
  BuildContext context,
  BodyMetric metric, {
  BodyRow? entry,
  double? last,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _ValueSheet(metric: metric, entry: entry, last: last),
);

/// Asks for a past or present day.
Future<DateTime?> pickPastDay(BuildContext context, DateTime initial) =>
    showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

class _ValueSheet extends StatefulWidget {
  final BodyMetric metric;
  final BodyRow? entry;
  final double? last;
  const _ValueSheet({required this.metric, this.entry, this.last});

  @override
  State<_ValueSheet> createState() => _ValueSheetState();
}

class _ValueSheetState extends State<_ValueSheet> {
  late final _entry = widget.entry;
  late DateTime _day = _entry == null
      ? DateUtils.dateOnly(DateTime.now())
      : dayFromKey(_entry.date);
  String _buffer = '';

  double? get _value => parseNumber(_buffer);
  bool get _valid {
    final (low, high) = widget.metric.limits;
    final value = _value;
    return value != null && value >= low && value <= high;
  }

  /// A changed date alone is worth saving too.
  double? get _toSave =>
      _valid ? _value : (_buffer.isEmpty ? _entry?.value : null);

  Future<void> _save() async {
    final value = _toSave;
    if (value == null) return;
    final progress = context.progress;
    final saved = await context.change(() async {
      await progress.saveBody(_day, {widget.metric: value});
      if (_entry != null && _entry.date != dayKey(_day)) {
        await progress.setBodyDeleted(_entry.id, deleted: true);
      }
    });
    if (saved && mounted) Navigator.pop(context);
  }

  Future<void> _pickDay() async {
    final day = await pickPastDay(context, _day);
    if (day != null && mounted) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (low, high) = widget.metric.limits;
    final hint = _entry?.value ?? widget.last;
    final isToday = daysBetween(_day, DateTime.now()) == 0;
    // Only once the number can't become valid by typing on.
    final wrong = (_value ?? 0) > high;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(TwSpace.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(t.metric(widget.metric), style: text.titleMedium),
                ),
                TextButton.icon(
                  onPressed: _pickDay,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(isToday ? t.today : shortDate(context, _day)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _buffer.isNotEmpty
                      ? (context.language == 'sr'
                            ? _buffer.replaceAll('.', ',')
                            : _buffer)
                      : hint == null
                      ? '–'
                      : t.number(hint),
                  style: text.displaySmall?.copyWith(
                    color: _buffer.isEmpty ? TwColors.textDisabled : null,
                  ),
                ),
                const SizedBox(width: TwSpace.xs),
                Text(widget.metric.unit, style: text.bodySmall),
              ],
            ),
            SizedBox(
              height: TwSpace.l,
              child: wrong
                  ? Text(
                      t.valueBetween(t.number(low), t.number(high)),
                      style: text.bodySmall?.copyWith(color: TwColors.negative),
                    )
                  : null,
            ),
            Numpad(
              decimals: true,
              onKey: (key) => setState(
                () => _buffer = applyNumpadKey(_buffer, key, decimals: true),
              ),
              onClose: () => Navigator.pop(context),
              onLog: _toSave == null ? null : _save,
              logLabel: t.save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Body tab: weight, and more measurements when turned on.
class BodyPage extends StatefulWidget {
  const BodyPage({super.key});

  @override
  State<BodyPage> createState() => _BodyPageState();
}

class _BodyPageState extends State<BodyPage> {
  bool _extras = false;

  @override
  void initState() {
    super.initState();
    context.progress.showsExtras().then((on) {
      if (mounted) setState(() => _extras = on);
    });
  }

  Future<void> _setExtras(bool on) async {
    final saved = await context.change(
      () => context.progress.setShowsExtras(on),
    );
    if (saved && mounted) setState(() => _extras = on);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return _MetricView(
      metric: BodyMetric.weight,
      extra: [
        Card(
          child: SwitchListTile(
            title: Text(t.moreMeasurements),
            subtitle: Text(t.moreMeasurementsBody),
            value: _extras,
            onChanged: _setExtras,
          ),
        ),
        if (_extras) const _Extras(),
      ],
    );
  }
}

class _Extras extends StatelessWidget {
  const _Extras();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final progress = context.progress;
    return LiveData<List<BodyRow>>(
      load: (_) => progress.bodyLog(),
      builder: (context, log) {
        BodyRow? latest(BodyMetric m) =>
            log.where((r) => r.metric == m).firstOrNull;
        final weight = latest(BodyMetric.weight)?.value;
        final height = latest(BodyMetric.height)?.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: TwSpace.s),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final m in BodyMetric.extras)
                    if (latest(m) case final row?)
                      ListTile(
                        title: Text(t.metric(m)),
                        subtitle: Text(
                          shortDate(context, dayFromKey(row.date)),
                        ),
                        trailing: Text(
                          '${t.number(row.value)} ${m.unit}',
                          style: text.labelLarge,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: Text(t.metric(m))),
                              body: _MetricView(metric: m),
                            ),
                          ),
                        ),
                      ),
                  if (weight != null && height != null)
                    ListTile(
                      title: Text(t.bmiFromHeight),
                      trailing: Text(
                        t.rounded(bmi(weight, height)),
                        style: text.labelLarge,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: TwSpace.s),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _MeasurementsPage(),
                ),
              ),
              child: Text(t.addMeasurements),
            ),
          ],
        );
      },
    );
  }
}

/// One measurement over time: number, chart and the entries.
class _MetricView extends StatefulWidget {
  final BodyMetric metric;
  final List<Widget> extra;
  const _MetricView({required this.metric, this.extra = const []});

  @override
  State<_MetricView> createState() => _MetricViewState();
}

class _MetricViewState extends State<_MetricView> {
  ChartRange _range = ChartRange.quarter;

  Future<void> _delete(BodyRow row) async {
    final t = AppLocalizations.of(context);
    final progress = context.progress;
    final done = await context.change(
      () => progress.setBodyDeleted(row.id, deleted: true),
    );
    if (!done || !mounted) return;
    context.showUndo(
      t.entryDeleted,
      () => progress.setBodyDeleted(row.id, deleted: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final metric = widget.metric;
    final isWeight = metric == BodyMetric.weight;
    final progress = context.progress;
    return LiveData<(List<BodyRow>, double?)>(
      load: (_) async => (
        await progress.bodyLog(metric),
        isWeight ? await progress.weightTarget() : null,
      ),
      builder: (context, data) {
        final (log, goal) = data;
        final all = ProgressRepository.points(log);
        // Averages use all values, also those just before the range.
        final averages = isWeight ? sevenDayAverage(all) : all;
        final start = _range.start(DateTime.now());
        bool shown(DateTime d) => start == null || !d.isBefore(start);
        final points = averages.where((p) => shown(p.day)).toList();
        final entries = log.where((r) => shown(dayFromKey(r.date))).toList();
        final add = FilledButton(
          onPressed: () =>
              logBody(context, metric, last: log.firstOrNull?.value),
          child: Text(isWeight ? t.logWeight : t.add),
        );
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (log.isEmpty) ...[
              if (isWeight)
                MessageView(
                  icon: Icons.monitor_weight,
                  title: t.noWeightTitle,
                  body: t.noWeightBody,
                ),
              add,
            ] else ...[
              RangePicker(
                value: _range,
                onChanged: (r) => setState(() => _range = r),
              ),
              const SizedBox(height: TwSpace.s),
              SectionCard(
                title: isWeight ? t.sevenDayAverage : t.metric(metric),
                children: [
                  Text(
                    '${isWeight ? t.rounded(averages.last.value) : t.number(all.last.value)} ${metric.unit}',
                    style: text.displaySmall,
                  ),
                  if (points.length > 1)
                    Text(
                      t.inPeriod(
                        '${t.signed(points.last.value - points.first.value)} '
                        '${metric.unit}',
                      ),
                      style: text.bodySmall,
                    ),
                  const SizedBox(height: TwSpace.m),
                  if (points.isEmpty)
                    Text(t.nothingInRange, style: text.bodySmall)
                  else
                    TrendChart(
                      points: points,
                      raw: isWeight
                          ? all.where((p) => shown(p.day)).toList()
                          : const [],
                      color: TwColors.body,
                      format: t.rounded,
                      goal: goal,
                    ),
                ],
              ),
              const SizedBox(height: TwSpace.s),
              add,
            ],
            const SizedBox(height: TwSpace.s),
            ...widget.extra,
            for (final row in entries)
              ListTile(
                contentPadding: const EdgeInsets.only(left: 14),
                title: Text('${t.number(row.value)} ${metric.unit}'),
                subtitle: Text(shortDate(context, dayFromKey(row.date))),
                onTap: () => logBody(context, metric, entry: row),
                trailing: IconButton(
                  tooltip: t.delete,
                  color: TwColors.textMuted,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => _delete(row),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// All optional measurements of one day on one form.
class _MeasurementsPage extends StatefulWidget {
  const _MeasurementsPage();

  @override
  State<_MeasurementsPage> createState() => _MeasurementsPageState();
}

class _MeasurementsPageState extends State<_MeasurementsPage> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final m in BodyMetric.extras) m: TextEditingController(),
  };
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final values = {
      for (final MapEntry(key: m, value: c) in _fields.entries)
        m: ?parseNumber(c.text),
    };
    final saved = await context.change(
      () => context.progress.saveBody(_day, values),
    );
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(t.addMeasurements)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(TwSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(t.fillWhatYouHave, style: text.bodySmall),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final day = await pickPastDay(context, _day);
                      if (day != null && mounted) setState(() => _day = day);
                    },
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(shortDate(context, _day)),
                  ),
                ],
              ),
              const SizedBox(height: TwSpace.s),
              for (final MapEntry(key: m, value: c) in _fields.entries) ...[
                TextFormField(
                  controller: c,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t.metric(m),
                    suffixText: m.unit,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final value = parseNumber(v);
                    final (low, high) = m.limits;
                    return value == null || value < low || value > high
                        ? t.valueBetween(t.number(low), t.number(high))
                        : null;
                  },
                ),
                const SizedBox(height: TwSpace.m),
              ],
              FilledButton(onPressed: _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}
