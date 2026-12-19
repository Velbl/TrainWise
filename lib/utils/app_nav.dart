import 'package:flutter/foundation.dart';

/// Switches the bottom-navigation tab and its segment from anywhere, so a Home
/// tile opens the real tab instead of pushing a second copy of the page.
///
/// `MainNavigation` registers the handler while it is mounted.
class AppNav {
  AppNav._();

  static const int train = 0; // 0 Workout, 1 History
  static const int food = 1;
  static const int home = 2;
  static const int body = 3;
  static const int progress = 4; // 0 Goals, 1 Charts

  static void Function(int tab, int? segment)? _handler;

  static void register(void Function(int tab, int? segment)? handler) =>
      _handler = handler;

  /// Returns false when no navigation shell is mounted.
  static bool goTo(int tab, [int? segment]) {
    final handler = _handler;
    if (handler == null) {
      debugPrint('AppNav.goTo($tab, $segment): no navigation shell');
      return false;
    }
    handler(tab, segment);
    return true;
  }
}
