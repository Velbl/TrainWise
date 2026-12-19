import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tw_theme.dart';
import '../utils/app_nav.dart';
import '../widgets/message_view.dart';
import '../widgets/settings_button.dart';
import 'segmented_domain_page.dart';

/// The shell: five tabs with Home in the middle, as in FinWise. All tabs stay
/// alive, so switching is instant and keeps their state.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _tab = AppNav.home;
  final _segments = {
    AppNav.train: ValueNotifier<int>(0),
    AppNav.progress: ValueNotifier<int>(0),
  };

  @override
  void initState() {
    super.initState();
    AppNav.register(_goTo);
  }

  @override
  void dispose() {
    AppNav.register(null);
    for (final s in _segments.values) {
      s.dispose();
    }
    super.dispose();
  }

  void _goTo(int tab, int? segment) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (segment != null) _segments[tab]?.value = segment;
    if (_tab != tab) setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget soon(int phase, IconData icon, String body) =>
        MessageView(icon: icon, title: t.comingPhase(phase), body: body);
    Widget single(String title, Widget body) => Scaffold(
      appBar: AppBar(title: Text(title), actions: const [SettingsButton()]),
      body: body,
    );
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          SegmentedDomainPage(
            segment: _segments[AppNav.train]!,
            segments: [
              (t.segWorkout, soon(2, Icons.fitness_center, t.soonWorkout)),
              (t.segHistory, soon(2, Icons.calendar_month, t.soonHistory)),
            ],
          ),
          single(t.navFood, soon(4, Icons.restaurant, t.soonFood)),
          single('TrainWise', soon(3, Icons.dashboard_rounded, t.soonHome)),
          single(t.navBody, soon(3, Icons.monitor_weight, t.soonBody)),
          SegmentedDomainPage(
            segment: _segments[AppNav.progress]!,
            segments: [
              (t.segGoals, soon(3, Icons.flag, t.soonGoals)),
              (t.segCharts, soon(3, Icons.show_chart, t.soonCharts)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _NavBar(
        selected: _tab,
        onSelected: (i) => _goTo(i, null),
        items: [
          (Icons.fitness_center, t.navTrain),
          (Icons.restaurant, t.navFood),
          (Icons.dashboard_rounded, t.navHome),
          (Icons.accessibility_new, t.navBody),
          (Icons.trending_up, t.navProgress),
        ],
      ),
    );
  }
}

/// FinWise's bottom bar: icon over a small label, mint when selected.
class _NavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;
  final List<(IconData, String)> items;

  const _NavBar({
    required this.selected,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TwColors.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, (icon, label)) in items.indexed)
              Expanded(
                child: Semantics(
                  selected: i == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: _color(i)),
                          const SizedBox(height: TwSpace.xs),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: _color(i)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _color(int i) => i == selected ? TwColors.accent : TwColors.textMuted;
}
