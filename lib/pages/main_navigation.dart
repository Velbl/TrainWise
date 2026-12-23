import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../theme/tw_theme.dart';
import '../data/database.dart';
import '../utils/app_nav.dart';
import '../utils/labels.dart';
import '../widgets/fit_text.dart';
import '../widgets/live_data.dart';
import '../widgets/settings_button.dart';
import '../widgets/sync_button.dart';
import 'body_page.dart';
import 'charts_page.dart';
import 'food_page.dart';
import 'goals_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'routines_page.dart';
import 'segmented_domain_page.dart';
import 'tour_page.dart';
import 'workout_page.dart';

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
    _resumeAfterStart();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showTourOnce();
    });
  }

  @override
  void dispose() {
    AppNav.register(null);
    for (final s in _segments.values) {
      s.dispose();
    }
    super.dispose();
  }

  /// Reopening the app during a workout returns straight to it.
  Future<void> _resumeAfterStart() async {
    final active = await context.training.activeWorkout();
    if (active != null && mounted) await openWorkout(context, active.id);
  }

  /// The first time Home opens, the feature tour is shown once.
  Future<void> _showTourOnce() async {
    final app = context.read<AppState>();
    if (!app.tourDue) return;
    await openTour(context);
  }

  void _goTo(int tab, int? segment) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (segment != null) _segments[tab]?.value = segment;
    if (_tab != tab) setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget single(String title, Widget body) => Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const [SyncButton(), SettingsButton()],
      ),
      body: body,
    );
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          SegmentedDomainPage(
            segment: _segments[AppNav.train]!,
            segments: [
              (t.segWorkout, const RoutinesPage()),
              (t.segHistory, const HistoryPage()),
            ],
          ),
          single(t.navFood, const FoodPage()),
          const HomePage(),
          single(t.navBody, const BodyPage()),
          SegmentedDomainPage(
            segment: _segments[AppNav.progress]!,
            segments: [
              (t.segGoals, const GoalsPage()),
              (t.segCharts, const ChartsPage()),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _ResumeBar(),
          _NavBar(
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
        ],
      ),
    );
  }
}

/// Shown on every tab while a workout is in progress.
class _ResumeBar extends StatelessWidget {
  const _ResumeBar();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return LiveData<(WorkoutRow?,)>(
      load: (repo) async => (await repo.activeWorkout(),),
      builder: (context, data) {
        final active = data.$1;
        if (active == null) return const SizedBox.shrink();
        return Material(
          color: TwColors.surfaceHigh,
          child: InkWell(
            onTap: () => openWorkout(context, active.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TwSpace.m,
                vertical: 12,
              ),
              child: Row(
                children: [
                  const Icon(Icons.play_arrow_rounded, color: TwColors.accent),
                  const SizedBox(width: TwSpace.s),
                  Expanded(
                    child: Text(
                      t.resumeWorkout,
                      style: text.labelLarge?.copyWith(color: TwColors.accent),
                    ),
                  ),
                  Text(
                    t.length(DateTime.now().difference(active.startedAt)),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
                          FitText(
                            label,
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
