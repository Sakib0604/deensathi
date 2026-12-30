import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';

/// Messages to everybody's phone, for the owner only (the rules check).
abstract interface class PushRepository {
  /// The newest message, or null before the first one.
  Future<Result<PushRequest?>> latest();
  Future<Result<void>> queue(Staff by, PushMessageDraft message);
  Future<Result<void>> withdraw(Staff by);
}
