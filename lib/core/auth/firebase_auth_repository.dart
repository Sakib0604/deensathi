import 'package:deensathi/core/auth/auth_repository.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase anonymous sign-in; Google can be linked to the same account
/// later, which keeps the uid.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository();

  @override
  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Future<Result<String>> signIn() async {
    final existing = currentUid;
    if (existing != null) return Ok(existing);
    try {
      final credential = await FirebaseAuth.instance.signInAnonymously();
      return Ok(credential.user!.uid);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      await FirebaseAuth.instance.currentUser?.delete();
      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      if (!_canOnlySignOut.contains(e.code)) return Err(firebaseFailure(e));
      await FirebaseAuth.instance.signOut();
      return const Ok(null);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  /// Already deleted, or signed in too long ago. An anonymous user has no way
  /// to sign in again, so an empty id without any data stays at Google.
  static const _canOnlySignOut = {
    'user-not-found',
    'user-token-expired',
    'requires-recent-login',
  };
}
