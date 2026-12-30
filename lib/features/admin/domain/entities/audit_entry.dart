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

  /// Written by the job (`jobs/`), never by the panel.
  publishSwitches,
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
}
