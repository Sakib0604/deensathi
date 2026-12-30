import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';

/// Feature switches. Only the owner may use it (the rules check).
abstract interface class SwitchesRepository {
  Future<Result<SwitchBoard>> board();

  /// Asks the publishing job for [values]; replaces an earlier request.
  Future<Result<void>> queue(Staff by, SwitchValues values);
  Future<Result<void>> withdraw(Staff by);

  /// Stops (or allows again) everything online on the server, at once.
  Future<Result<void>> setOnlineOff(Staff by, {required bool isOff});
}
