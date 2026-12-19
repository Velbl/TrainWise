import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// Asks the browser not to evict this site's data when space runs low.
/// Returns whether that is granted; false also when the request fails.
Future<bool?> requestPersistentStorage() async {
  try {
    final storage = web.window.navigator.storage;
    if ((await storage.persisted().toDart).toDart) return true;
    return (await storage.persist().toDart).toDart;
  } catch (e) {
    debugPrint('Persistent storage request failed: $e');
    return false;
  }
}

/// Whether the app isn't installed and could be put on the home screen.
bool get runsInBrowserTab =>
    !web.window.matchMedia('(display-mode: standalone)').matches;
