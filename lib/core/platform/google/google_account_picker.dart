import 'package:deensathi/core/error/app_failure.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';

/// Android's own "choose an account" sheet. Not used on the web, where
/// Firebase opens a pop-up.
class GoogleAccountPicker {
  const GoogleAccountPicker();

  static Future<void>? _ready;

  static GoogleSignInPlatform get _google => GoogleSignInPlatform.instance;

  /// Proof for Firebase of the chosen account. `cancelled` when the user
  /// closed the sheet. Needs the web client in `google-services.json`, which
  /// is there once the app's SHA-1 is registered.
  Future<String> idToken() async {
    try {
      await (_ready ??= _google.init(const InitParameters()));
      final chosen = await _google.authenticate(const AuthenticateParameters());
      final token = chosen.authenticationTokens.idToken;
      if (token == null) {
        throw const AppFailure(FailureType.unknown, message: 'No id token');
      }
      return token;
    } on GoogleSignInException catch (e) {
      throw AppFailure(
        e.code == GoogleSignInExceptionCode.canceled
            ? FailureType.cancelled
            : FailureType.unknown,
        message: 'google/${e.code.name}',
      );
    }
  }

  /// So the next sign-in asks which account again. Never fails: the user is
  /// signed out of the app either way.
  Future<void> forget() async {
    try {
      await (_ready ??= _google.init(const InitParameters()));
      await _google.signOut(const SignOutParams());
    } on Object {
      // Only the choice of account is remembered.
    }
  }
}
