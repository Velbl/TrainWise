import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tw_theme.dart';

/// A row of chips that scrolls sideways: "All", then one per category. One
/// category at a time; tapping the chosen one again clears it.
class CategoryChips<T> extends StatelessWidget {
  final List<T> categories;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T?> onChanged;
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget chip(String text, bool chosen, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: TwSpace.xs),
      child: ChoiceChip(
        label: Text(text),
        selected: chosen,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) => onTap(),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: TwSpace.xs),
      child: Row(
        children: [
          chip(t.categoryAll, selected == null, () => onChanged(null)),
          for (final c in categories)
            chip(
              label(c),
              selected == c,
              () => onChanged(selected == c ? null : c),
            ),
        ],
      ),
    );
  }
}

/// Shown instead of an empty list when the search finds nothing in the chosen
/// category.
class SearchInAll extends StatelessWidget {
  final VoidCallback onTap;
  const SearchInAll({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.search, color: TwColors.accent),
    title: Text(
      AppLocalizations.of(context).searchInAll,
      style: const TextStyle(color: TwColors.accent),
    ),
    onTap: onTap,
  );
}
