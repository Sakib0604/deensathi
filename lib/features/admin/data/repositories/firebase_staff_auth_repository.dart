import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/staff_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Google sign-in in a pop-up (web only, like the panel).
class FirebaseStaffAuthRepository implements StaffAuthRepository {
  const FirebaseStaffAuthRepository();

  @override
  Stream<Staff?> watch() =>
      FirebaseAuth.instance.authStateChanges().asyncMap((user) async {
        if (user == null) return null;
        try {
          // Refreshed, so a role given or taken away counts at once.
          final token = await user.getIdTokenResult(true);
          return Staff(
            uid: user.uid,
            label: user.email ?? user.displayName ?? user.uid,
            role: StaffRole.fromClaim(token.claims?['role']),
          );
        } on Object catch (e) {
          throw firebaseFailure(e);
        }
      });

  @override
  Future<Result<void>> signIn() async {
    try {
      await FirebaseAuth.instance.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
      return const Ok(null);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      return const Ok(null);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
