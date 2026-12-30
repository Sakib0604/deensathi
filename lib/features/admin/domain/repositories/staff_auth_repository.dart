import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';

/// Google sign-in for the panel. Separate from the app's own sign-in, which
/// is anonymous.
abstract interface class StaffAuthRepository {
  /// Who is signed in, now and after every change. Emits an `AppFailure`
  /// when the role can't be checked.
  Stream<Staff?> watch();

  Future<Result<void>> signIn();
  Future<Result<void>> signOut();
}
