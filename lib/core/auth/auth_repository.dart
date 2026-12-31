import 'package:deensathi/core/error/result.dart';

/// Who is using the online features. The offline app never needs this:
/// nothing is created until [signIn].
abstract interface class AuthRepository {
  /// Null while nobody is signed in on this phone.
  String? get currentUid;

  /// The Google account linked on this phone, or null for an anonymous
  /// account. Shown to the user only; never written to the database.
  String? get googleEmail;

  /// Whether this platform can sign in with Google (iOS comes later, with
  /// Sign in with Apple).
  bool get supportsGoogle;

  /// Links Google to the account on this phone, which keeps its uid. If that
  /// Google account already has another account (made on another phone), this
  /// phone moves to it: [leaveOld] first clears the old one's data, and an
  /// `Err` from it stops everything. `cancelled` when the user closed it.
  Future<Result<void>> signInWithGoogle({
    required Future<Result<void>> Function(String uid) leaveOld,
  });

  /// Only for Google accounts: nobody could come back to an anonymous one.
  Future<Result<void>> signOut();

  /// The uid, creating an anonymous account the first time.
  Future<Result<String>> signIn();

  /// Deletes the account for good; the next [signIn] makes a new one.
  /// Delete its data first: nobody can reach it afterwards.
  Future<Result<void>> deleteAccount();
}
