import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

const _url = 'https://accounts.google.com/gsi/client';

/// Makes sure Google's sign-in script is there, or throws.
///
/// The plugin requests it once, when the app starts. After an offline start
/// that request has failed and the plugin would wait forever. Loading the
/// script again completes the plugin's own wait: the script calls the
/// `onGoogleLibraryLoad` that the plugin left on the window.
Future<void> ensureGoogleScript() async {
  // The script may come from the browser's cache; without a connection the
  // sign-in window would then open empty.
  if (!web.window.navigator.onLine) throw StateError('No connection');
  if (globalContext.has('google')) return;
  final done = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = _url
    ..async = true;
  script.onload = (web.Event _) {
    if (!done.isCompleted) done.complete();
  }.toJS;
  script.onerror = (web.Event _) {
    if (!done.isCompleted) done.completeError(StateError('Google unreachable'));
  }.toJS;
  web.document.head!.appendChild(script);
  try {
    await done.future.timeout(const Duration(seconds: 15));
  } catch (_) {
    script.remove();
    rethrow;
  }
}
