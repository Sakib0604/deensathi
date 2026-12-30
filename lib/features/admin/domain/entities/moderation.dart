import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';

/// What replaces a bad name. The rules accept exactly these (a test keeps
/// `firebase/firestore.rules` the same), so a moderator can never write a
/// name of their own. Bangla, because the people in the group see them.
abstract final class NeutralNames {
  static const String user = 'সদস্য';
  static const String group = 'গ্রুপ খতম';
}

/// A group, or one member of it, that reports are about.
class ReportTarget {
  const ReportTarget({required this.groupId, this.memberUid});

  final String groupId;
  final String? memberUid;

  bool get isMember => memberUid != null;

  /// The report's id without the reporter; the audit log uses it.
  String get id => '${groupId}_${memberUid ?? 'group'}';

  @override
  bool operator ==(Object other) =>
      other is ReportTarget &&
      other.groupId == groupId &&
      other.memberUid == memberUid;

  @override
  int get hashCode => Object.hash(groupId, memberUid);
}

class Report {
  const Report({
    required this.id,
    required this.target,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final ReportTarget target;
  final ReportReason reason;
  final DateTime createdAt;
}

/// Every open report about one target, handled together.
class ReportCase {
  const ReportCase({required this.target, required this.reports});

  final ReportTarget target;

  /// Oldest first; never empty.
  final List<Report> reports;

  DateTime get since => reports.first.createdAt;

  /// How often each reason was given, most frequent first.
  List<(ReportReason, int)> get reasons {
    final counts = <ReportReason, int>{};
    for (final r in reports) {
      counts[r.reason] = (counts[r.reason] ?? 0) + 1;
    }
    return [for (final e in counts.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// Most reports first, then the longest waiting.
  static List<ReportCase> queue(List<Report> reports) {
    final byTarget = <ReportTarget, List<Report>>{};
    for (final r in reports) {
      (byTarget[r.target] ??= []).add(r);
    }
    return [
      for (final e in byTarget.entries)
        ReportCase(
          target: e.key,
          reports: e.value..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        ),
    ]..sort((a, b) {
      final byCount = b.reports.length.compareTo(a.reports.length);
      return byCount != 0 ? byCount : a.since.compareTo(b.since);
    });
  }
}

/// As much of a group as a moderator needs.
class ModeratedGroup {
  const ModeratedGroup({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.inviteCode,
    required this.members,
    required this.doneCount,
  });

  final String id;
  final String name;
  final String ownerUid;
  final String inviteCode;

  /// uid → name.
  final Map<String, String> members;
  final int doneCount;

  bool get hasNeutralName => name == NeutralNames.group;
}

class ModeratedUser {
  const ModeratedUser({
    required this.uid,
    required this.name,
    required this.isBlocked,
    required this.groupIds,
  });

  final String uid;
  final String name;
  final bool isBlocked;
  final List<String> groupIds;

  bool get hasNeutralName => name == NeutralNames.user;
}

enum ModerationAction {
  resetUserName,
  blockUser,
  unblockUser,
  resetGroupName,
  deleteGroup,
  resolveReports,
  dismissReports,
}

/// One line of the audit log.
class AuditEntry {
  const AuditEntry({
    required this.action,
    required this.targetId,
    required this.actorUid,
    required this.actorRole,
    required this.at,
  });

  final ModerationAction action;
  final String targetId;
  final String actorUid;
  final String actorRole;
  final DateTime at;
}
