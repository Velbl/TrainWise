/// Only browsers can evict stored data; null means "does not apply".
Future<bool?> requestPersistentStorage() async => null;

/// Whether the app isn't installed and could be put on the home screen.
bool get runsInBrowserTab => false;
