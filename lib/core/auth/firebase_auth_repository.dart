import 'package:deensathi/core/auth/auth_repository.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/core/platform/google/google_account_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase sign-in: anonymous first; Google can be linked to the same
/// account later, which keeps the uid.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository([this._picker = const GoogleAccountPicker()]);

  final GoogleAccountPicker _picker;

  static FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  String? get googleEmail {
    for (final p in _auth.currentUser?.providerData ?? const <UserInfo>[]) {
      if (p.providerId == GoogleAuthProvider.PROVIDER_ID) return p.email ?? '';
    }
    return null;
  }

  @override
  bool get supportsGoogle =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<Result<String>> signIn() async {
    final existing = currentUid;
    if (existing != null) return Ok(existing);
    try {
      final credential = await _auth.signInAnonymously();
      return Ok(credential.user!.uid);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  @override
  Future<Result<void>> signInWithGoogle({
    required Future<Result<void>> Function(String uid) leaveOld,
  }) async {
    if (googleEmail != null) return const Ok(null);
    try {
      final taken = await _linkOrSignIn();
      if (taken == null) return const Ok(null);
      final old = _auth.currentUser;
      if (old != null) {
        final left = await leaveOld(old.uid);
        if (left is Err) return left;
        try {
          await old.delete();
        } on FirebaseAuthException {
          // Only an empty id without any data stays at Google.
        }
      }
      await _auth.signInWithCredential(taken);
      return const Ok(null);
    } on Object catch (e) {
      return Err(_failure(e));
    }
  }

  /// Null when done; otherwise the proof of a Google account that already
  /// has an account of its own.
  Future<AuthCredential?> _linkOrSignIn() async {
    final user = _auth.currentUser;
    final credential = kIsWeb ? null : await _pick();
    try {
      if (credential != null) {
        await (user == null
            ? _auth.signInWithCredential(credential)
            : user.linkWithCredential(credential));
      } else {
        await (user == null
            ? _auth.signInWithPopup(_popup())
            : user.linkWithPopup(_popup()));
      }
      return null;
    } on FirebaseAuthException catch (e) {
      final proof = e.credential ?? credential;
      if (!_hasOwnAccount.contains(e.code) || proof == null) rethrow;
      return proof;
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      if (!kIsWeb && supportsGoogle) await _picker.forget();
      return const Ok(null);
    } on Object catch (e) {
      return Err(_failure(e));
    }
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return const Ok(null);
    try {
      try {
        await user.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login' && googleEmail != null) {
          await _confirmGoogle(user);
          await user.delete();
        } else if (_canOnlySignOut.contains(e.code)) {
          await _auth.signOut();
        } else {
          rethrow;
        }
      }
      return const Ok(null);
    } on Object catch (e) {
      return Err(_failure(e));
    }
  }

  /// Google accounts hold an email address, so they are really deleted, even
  /// if the user has to choose their account once more.
  Future<void> _confirmGoogle(User user) async {
    await (kIsWeb
        ? user.reauthenticateWithPopup(_popup())
        : user.reauthenticateWithCredential(await _pick()));
  }

  Future<AuthCredential> _pick() async =>
      GoogleAuthProvider.credential(idToken: await _picker.idToken());

  static GoogleAuthProvider _popup() =>
      GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});

  static AppFailure _failure(Object e) =>
      e is FirebaseAuthException && _closed.contains(e.code)
      ? AppFailure(FailureType.cancelled, message: e.code)
      : firebaseFailure(e);

  static const _closed = {
    'popup-closed-by-user',
    'cancelled-popup-request',
    'user-cancelled',
  };

  static const _hasOwnAccount = {
    'credential-already-in-use',
    'email-already-in-use',
  };

  /// Already deleted, or signed in too long ago. An anonymous user has no way
  /// to sign in again, so an empty id without any data stays at Google.
  static const _canOnlySignOut = {
    'user-not-found',
    'user-token-expired',
    'requires-recent-login',
  };
}
