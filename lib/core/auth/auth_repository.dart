import 'package:deensathi/core/error/result.dart';

/// Who is using the online features. The offline app never needs this:
/// nothing is created until [signIn].
abstract interface class AuthRepository {
  /// Null while nobody is signed in on this phone.
  String? get currentUid;

  /// The uid, creating an anonymous account the first time.
  Future<Result<String>> signIn();

  /// Deletes the account for good; the next [signIn] makes a new one.
  /// Delete its data first: nobody can reach it afterwards.
  Future<Result<void>> deleteAccount();
}
