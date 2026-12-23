import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_state.dart';
import '../theme/tw_theme.dart';

/// Opens the feature tour; it counts as seen however it is left.
Future<void> openTour(BuildContext context) async {
  final app = context.read<AppState>();
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const TourPage()));
  await app.markTourSeen();
}

/// Five short pages that explain what the app does. No data, no network.
class TourPage extends StatefulWidget {
  const TourPage({super.key});

  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pages = [
      (
        Icons.fitness_center,
        TwColors.accent,
        t.tourTrainTitle,
        t.tourTrainBody,
      ),
      (
        Icons.view_list,
        TwColors.strength,
        t.tourExercisesTitle,
        t.tourExercisesBody,
      ),
      (Icons.restaurant, TwColors.food, t.tourFoodTitle, t.tourFoodBody),
      (Icons.accessibility_new, TwColors.body, t.tourBodyTitle, t.tourBodyBody),
      (
        Icons.trending_up,
        TwColors.accent,
        t.tourProgressTitle,
        t.tourProgressBody,
      ),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          if (!last)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(t.skip),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (icon, color, title, body) in pages)
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(TwSpace.l),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: TwSpace.l),
                          ExcludeSemantics(
                            child: Icon(icon, size: 96, color: color),
                          ),
                          const SizedBox(height: TwSpace.l),
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: text.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: TwSpace.m),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: text.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Semantics(
              label: t.tourPage(_page + 1, pages.length),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.all(TwSpace.xs),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _page
                              ? TwColors.accent
                              : TwColors.outline,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(TwSpace.m),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => last
                      ? Navigator.of(context).pop()
                      : _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                  child: Text(last ? t.tourStart : t.tourNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
