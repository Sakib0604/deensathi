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
}
