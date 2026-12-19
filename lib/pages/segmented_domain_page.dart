import 'package:flutter/material.dart';

import '../widgets/settings_button.dart';
import '../widgets/sync_button.dart';

/// A tab with equal views behind a segmented toggle, as in FinWise
/// (Workout | History, Goals | Charts). [segment] is switched by `AppNav` too.
class SegmentedDomainPage extends StatelessWidget {
  final ValueNotifier<int> segment;
  final List<(String, Widget)> segments;

  const SegmentedDomainPage({
    super.key,
    required this.segment,
    required this.segments,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: segment,
      builder: (context, index, _) => Scaffold(
        appBar: AppBar(
          titleSpacing: 12,
          title: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final (i, (label, _)) in segments.indexed)
                ButtonSegment(value: i, label: Text(label, maxLines: 1)),
            ],
            selected: {index},
            onSelectionChanged: (s) => segment.value = s.first,
          ),
          actions: const [SyncButton(), SettingsButton()],
        ),
        body: IndexedStack(
          index: index,
          children: [for (final (_, child) in segments) child],
        ),
      ),
    );
  }
}
