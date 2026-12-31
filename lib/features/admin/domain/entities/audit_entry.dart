import 'package:deensathi/features/admin/domain/entities/subject.dart';

/// Everything the panel and the publishing job write down.
enum AuditAction {
  resetUserName,
  blockUser,
  unblockUser,
  resetGroupName,
  deleteGroup,
  resolveReports,
  dismissReports,
  requestSwitches,
  withdrawSwitches,
  onlineOff,
  onlineOn,
  draftPrayerTimes,
  withdrawPrayerTimes,
  approvePrayerTimes,
  rejectPrayerTimes,
  queueMessage,
  withdrawMessage,
  requestBanner,
  withdrawBanner,

  // Written by the jobs (`jobs/`), never by the panel.
  publishSwitches,
  publishPrayerTimes,
  sendMessage,
  publishBanner;

  bool get isFromJob => index >= publishSwitches.index;
}

/// One line of the audit log.
class AuditEntry {
  const AuditEntry({
    required this.action,
    required this.targetId,
    required this.actorUid,
    required this.actorRole,
    required this.at,
    this.detail,
  });

  final AuditAction action;
  final String targetId;
  final String actorUid;
  final String actorRole;
  final DateTime at;

  /// What the job changed.
  final String? detail;

  /// The page about what was changed, if it can still exist.
  Subject? get subject => switch (action) {
    AuditAction.resetUserName ||
    AuditAction.blockUser ||
    AuditAction.unblockUser => PersonSubject(targetId),
    AuditAction.resetGroupName => GroupSubject(targetId),
    _ => null,
  };
}
