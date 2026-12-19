import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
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
  ///
  /// On the web the token can arrive a moment after sign-in, or the scopes may
  /// have to be granted first, so this waits until the APIs can be used.
  Future<String?> signIn() async {
    await ensureGoogleScript();
    // Without this, Android would return the same expired account.
    if (_google.currentUser != null) await _google.signOut();
    final account = await _google.signIn();
    if (account == null) return null;
    if (kIsWeb) {
      for (final ms in const [0, 400, 1000, 2000]) {
        await Future<void>.delayed(Duration(milliseconds: ms));
        if (await _hasToken()) return account.email;
        if (ms > 0) await _google.requestScopes(scopes);
      }
      if (!await _hasToken()) {
        throw StateError('Google did not return an access token.');
      }
    }
    return account.email;
  }

  Future<bool> _hasToken() async {
    final token = (await _google.currentUser?.authentication)?.accessToken;
    return token != null &&
        await _google.canAccessScopes(scopes, accessToken: token);
  }

  /// A client for the Google APIs. Never opens a window: throws
  /// [SignInExpired] when only the user can renew the sign-in.
  Future<auth.AuthClient> client() async {
    if (kIsWeb) {
      // The browser keeps the token for an hour, and only until a reload.
      if (!await _hasToken()) throw const SignInExpired();
    } else if (_google.currentUser == null) {
      try {
        await _google.signInSilently(suppressErrors: false);
      } on PlatformException catch (e) {
        if (e.code == GoogleSignIn.kSignInRequiredError) {
          throw const SignInExpired();
        }
        rethrow;
      }
    }
    try {
      return await _google.authenticatedClient() ??
          (throw const SignInExpired());
    } on PlatformException catch (e) {
      if (e.code == GoogleSignInAccount.kUserRecoverableAuthError) {
        throw const SignInExpired();
      }
      rethrow;
    }
  }

  /// Forgets a token Google refused, so the next one is new.
  Future<void> dropToken() async {
    if (!kIsWeb) await _google.currentUser?.clearAuthCache();
  }

  Future<void> signOut() => _google.signOut();
}

/// Only the user can renew the Google sign-in.
class SignInExpired implements Exception {
  const SignInExpired();
  @override
  String toString() => 'Google sign-in has expired.';
}
