import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';

/// Reports and what can be done about them. Every change is written together
/// with an audit entry in the name of `by`; the rules refuse it otherwise.
abstract interface class ModerationRepository {
  Future<Result<List<Report>>> openReports();

  /// Null when it was deleted.
  Future<Result<ModeratedGroup?>> group(String id);
  Future<Result<ModeratedUser?>> user(String uid);
  Future<Result<List<ModeratedUser>>> blockedUsers();

  /// The group behind an invite, or the person or group with this id. Null
  /// when there is none.
  Future<Result<Subject?>> find(LookupInput input);

  /// Here and in every group. They may choose another name afterwards.
  Future<Result<void>> resetUserName(Staff by, String uid);

  /// Also resets the name. They stay in their groups but can only leave.
  Future<Result<void>> blockUser(Staff by, String uid);
  Future<Result<void>> unblockUser(Staff by, String uid);
  Future<Result<void>> resetGroupName(Staff by, String groupId);
  Future<Result<void>> deleteGroup(Staff by, String groupId);

  /// [dismissed]: the report was looked at and nothing was wrong.
  Future<Result<void>> close(
    Staff by,
    ReportCase reportCase, {
    required bool dismissed,
  });

  /// Newest first. Only the owner may read it.
  Future<Result<List<AuditEntry>>> auditLog();
}
