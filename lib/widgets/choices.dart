import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/training.dart';
import '../theme/tw_theme.dart';
import '../utils/labels.dart';

/// Strength | Hypertrophy | Endurance, one tap.
class TrainingTypePicker extends StatelessWidget {
  final TrainingType value;
  final ValueChanged<TrainingType> onChanged;
  const TrainingTypePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<TrainingType>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: TwColors.strength.withValues(alpha: 0.2),
          selectedForegroundColor: TwColors.strengthText,
          padding: const EdgeInsets.symmetric(horizontal: TwSpace.xs),
          minimumSize: const Size(0, 44),
        ),
        segments: [
          for (final type in TrainingType.values)
            ButtonSegment(
              value: type,
              label: Text(
                t.trainingType(type),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

/// How it felt, 1-5. Tapping the chosen one clears it.
class FeelingPicker extends StatelessWidget {
  final int? value;
  final ValueChanged<int?> onChanged;
  const FeelingPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 1; i <= 5; i++) ...[
              if (i > 1) const SizedBox(width: TwSpace.s),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == value,
                  child: Material(
                    color: i == value
                        ? TwColors.accent.withValues(alpha: 0.2)
                        : TwColors.surfaceHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(TwRadius.medium),
                      side: i == value
                          ? const BorderSide(color: TwColors.accent)
                          : BorderSide.none,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onChanged(i == value ? null : i),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            '$i',
                            style: text.titleMedium?.copyWith(
                              color: i == value ? TwColors.accent : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: TwSpace.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(t.feelingLow, style: text.bodySmall),
            Text(t.feelingHigh, style: text.bodySmall),
          ],
        ),
      ],
    );
  }
}

/// A whole number with minus and plus buttons.
class NumberStepper extends StatelessWidget {
  final String label;
  final int value;
  final int min, max;
  final ValueChanged<int> onChanged;
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    this.min = 1,
    this.max = 99,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          tooltip: t.less(label),
          color: TwColors.accent,
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: t.moreOf(label),
          color: TwColors.accent,
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Asks for a short text; null when cancelled or empty.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
}) async {
  final controller = TextEditingController(text: initial);
  final t = AppLocalizations.of(context);
  final result = await showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(dialog, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, controller.text),
          child: Text(t.save),
        ),
      ],
    ),
  );
  final text = result?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// Asks before something that can't be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: TwColors.negative),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
