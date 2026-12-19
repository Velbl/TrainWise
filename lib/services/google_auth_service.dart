import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/googleapis_auth.dart' as auth;

import 'google_script.dart';

/// Google sign-in. Nothing here runs at start: the app opens from local data.
class GoogleAuthService {
  /// Public identifier of the web OAuth client, not a secret.
  static const clientId =
      '377283307743-aaphs6v2p81a3hcstjuqq16l4e38vtq7.apps.googleusercontent.com';

  /// Only non-sensitive scopes: others would need Google verification.
  /// drive.file covers just the files this app creates.
  static const scopes = ['email', 'https://www.googleapis.com/auth/drive.file'];

  late final GoogleSignIn _google = GoogleSignIn(
    scopes: scopes,
    clientId: kIsWeb ? clientId : null,
    // Not supported by the web plugin.
    serverClientId: kIsWeb ? null : clientId,
  );

  /// Opens Google's sign-in. Null when the user closed it. Throws on failure.
  Future<String?> signIn() async {
    await ensureGoogleScript();
    return (await _google.signIn())?.email;
  }

  /// A client for the Google APIs. On the web the token can arrive a moment
  /// after sign-in, or the scopes may have to be granted first.
  Future<auth.AuthClient> client() async {
    await ensureGoogleScript();
    const delays = [0, 400, 1000, 2000];
    for (final (attempt, ms) in delays.indexed) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(milliseconds: ms));
        if (!await _google.canAccessScopes(scopes)) {
          await _google.requestScopes(scopes);
        }
      }
      final client = await _google.authenticatedClient();
      if (client != null) return client;
      if (!kIsWeb) break;
    }
    throw StateError('Google did not return an access token.');
  }

  Future<void> signOut() => _google.signOut();
}
