import 'package:flutter/material.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../theme/tw_theme.dart';
import '../utils/format.dart';
import '../utils/labels.dart';

enum SetField { kg, reps, seconds }

/// The fixed bottom area that logs a set with one hand: steppers for kg and
/// reps, an in-app numpad when a number is tapped, and one big button.
class SetDock extends StatelessWidget {
  final ExerciseRow exercise;
  final String title;
  final String subtitle;

  /// The newest values, also between two frames: quick taps must add up.
  final SetValues Function() current;

  /// The field typed into, with the digits so far.
  final SetField? pad;
  final String buffer;
  final bool done;
  final ValueChanged<SetValues> onChanged;
  final void Function(SetField? field) onPad;
  final ValueChanged<String> onKey;
  final VoidCallback onLog;

  const SetDock({
    super.key,
    required this.exercise,
    required this.title,
    required this.subtitle,
    required this.current,
    required this.pad,
    required this.buffer,
    required this.done,
    required this.onChanged,
    required this.onPad,
    required this.onKey,
    required this.onLog,
  });

  void _step(SetField field, int direction) {
    final values = current();
    double up(double? from, double step, double min) {
      final next = (from ?? 0) + direction * step;
      return next < min ? min : (next * 100).roundToDouble() / 100;
    }

    onChanged(
      SetValues(
        kg: field == SetField.kg
            ? up(values.kg, exercise.weightStep, 0)
            : values.kg,
        reps: field == SetField.reps
            ? up(values.reps?.toDouble(), 1, 1).round()
            : values.reps,
        seconds: field == SetField.seconds
            ? up(values.seconds?.toDouble(), 5, 5).round()
            : values.seconds,
        warmup: values.warmup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final values = current();
    final isTime = exercise.type == ExerciseType.time;
    Widget field(SetField f, String label, String value) => Expanded(
      child: _Number(
        label: label,
        value: pad == f && buffer.isNotEmpty
            ? (t.localeName.startsWith('sr')
                  ? buffer.replaceAll('.', ',')
                  : buffer)
            : value,
        active: pad == f,
        onTap: () => onPad(f),
        onStep: pad == f ? null : (d) => _step(f, d),
      ),
    );
    return Material(
      color: TwColors.surface,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: TwColors.outline),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TwRadius.large),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge,
                    ),
                  ),
                  const SizedBox(width: TwSpace.s),
                  Text(subtitle, style: text.bodySmall),
                ],
              ),
              const SizedBox(height: TwSpace.s),
              Row(
                children: [
                  if (isTime)
                    field(SetField.seconds, t.seconds, '${values.seconds ?? 0}')
                  else ...[
                    field(
                      SetField.kg,
                      exercise.type == ExerciseType.bodyweight
                          ? t.addedKg
                          : t.kg,
                      t.weight(exercise.type, values.kg),
                    ),
                    const SizedBox(width: TwSpace.s),
                    field(SetField.reps, t.reps, '${values.reps ?? '–'}'),
                  ],
                ],
              ),
              const SizedBox(height: TwSpace.s),
              if (pad == null)
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton(
                    onPressed: onLog,
                    child: Text(
                      done ? t.done : t.logSet,
                      style: text.titleMedium?.copyWith(color: TwColors.bg),
                    ),
                  ),
                )
              else
                Numpad(
                  decimals: pad == SetField.kg,
                  onKey: onKey,
                  onClose: () => onPad(null),
                  onLog: onLog,
                  logLabel: done ? t.done : t.logSet,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final String label, value;
  final bool active;
  final VoidCallback onTap;
  final ValueChanged<int>? onStep;
  const _Number({
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget step(int direction, IconData icon, String tooltip) => SizedBox(
      width: 48,
      height: 64,
      child: IconButton(
        tooltip: tooltip,
        color: TwColors.accent,
        onPressed: () => onStep!(direction),
        icon: Icon(icon),
      ),
    );
    return Material(
      color: TwColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TwRadius.medium),
        side: active
            ? const BorderSide(color: TwColors.accent, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          if (onStep != null) step(-1, Icons.remove, t.less(label)),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 64,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      child: Text(
                        value,
                        style: text.headlineSmall?.copyWith(height: 1.1),
                      ),
                    ),
                    FittedBox(child: Text(label, style: text.bodySmall)),
                  ],
                ),
              ),
            ),
          ),
          if (onStep != null) step(1, Icons.add, t.moreOf(label)),
        ],
      ),
    );
  }
}

/// The in-app number pad with one big confirm key.
class Numpad extends StatelessWidget {
  final bool decimals;
  final ValueChanged<String> onKey;
  final VoidCallback onClose;
  final VoidCallback? onLog;
  final String logLabel;
  const Numpad({
    super.key,
    required this.decimals,
    required this.onKey,
    required this.onClose,
    required this.onLog,
    required this.logLabel,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget key(
      Widget child, {
      required VoidCallback? onTap,
      String? label,
      double height = 52,
      Color color = TwColors.surfaceHigh,
    }) => Semantics(
      label: label,
      button: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(TwRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Center(child: child),
          ),
        ),
      ),
    );
    Widget digit(String d) =>
        key(Text(d, style: text.headlineSmall), onTap: () => onKey(d));
    final point = t.localeName.startsWith('sr') ? ',' : '.';
    const gap = SizedBox(width: TwSpace.s, height: TwSpace.s);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              for (final (i, row) in [
                [digit('1'), digit('2'), digit('3')],
                [digit('4'), digit('5'), digit('6')],
                [digit('7'), digit('8'), digit('9')],
                [
                  decimals
                      ? key(
                          Text(point, style: text.headlineSmall),
                          onTap: () => onKey('.'),
                        )
                      : const SizedBox.shrink(),
                  digit('0'),
                  key(
                    const Icon(Icons.expand_more),
                    label: t.closePad,
                    onTap: onClose,
                  ),
                ],
              ].indexed) ...[
                if (i > 0) gap,
                Row(
                  children: [
                    for (final (j, child) in row.indexed) ...[
                      if (j > 0) gap,
                      Expanded(child: child),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        gap,
        Expanded(
          child: Column(
            children: [
              key(
                const Icon(Icons.backspace_outlined),
                label: t.deleteDigit,
                onTap: () => onKey('back'),
              ),
              gap,
              key(
                Padding(
                  padding: const EdgeInsets.all(TwSpace.xs),
                  child: Text(
                    logLabel,
                    textAlign: TextAlign.center,
                    style: text.labelLarge?.copyWith(color: TwColors.bg),
                  ),
                ),
                color: onLog == null ? TwColors.outline : TwColors.accent,
                height: 52 * 3 + TwSpace.s * 2,
                onTap: onLog,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The value after typing [key], with the new buffer.
(String, SetValues) typeInto(
  SetField field,
  String buffer,
  String key,
  SetValues v,
) {
  final next = applyNumpadKey(buffer, key, decimals: field == SetField.kg);
  final number = parseNumber(next);
  // An empty or zero entry isn't a value yet: keep the old one.
  if (number == null || (field != SetField.kg && number < 1)) return (next, v);
  return (
    next,
    SetValues(
      kg: field == SetField.kg ? number : v.kg,
      reps: field == SetField.reps ? number.round() : v.reps,
      seconds: field == SetField.seconds ? number.round() : v.seconds,
      warmup: v.warmup,
    ),
  );
}
