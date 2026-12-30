import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';

/// Reads documents for the panel. Null for one that can't be understood.
abstract final class ModerationDto {
  static Report? report(String id, Map<String, Object?> d) {
    if (d case {
      'target': {'groupId': final String groupId, 'type': final String type},
      'reason': final String reason,
      'createdAt': final DateTime createdAt,
    }) {
      final uid = (d['target']! as Map<Object?, Object?>)['uid'];
      if ((type == 'member') != (uid is String)) return null;
      return Report(
        id: id,
        target: ReportTarget(
          groupId: groupId,
          memberUid: uid is String ? uid : null,
        ),
        reason: ReportReason.values.asNameMap()[reason] ?? ReportReason.other,
        createdAt: createdAt,
      );
    }
    return null;
  }

  static ModeratedGroup? group(String id, Map<String, Object?> d) {
    if (d case {
      'name': final String name,
      'ownerUid': final String ownerUid,
      'inviteCode': final String inviteCode,
      'members': final Map<Object?, Object?> members,
    }) {
      return ModeratedGroup(
        id: id,
        name: name,
        ownerUid: ownerUid,
        inviteCode: inviteCode,
        doneCount: d['doneCount'] is int ? d['doneCount']! as int : 0,
        members: {
          for (final e in members.entries)
            if (e case MapEntry(
              key: final String uid,
              value: {'name': final String name},
            ))
              uid: name,
        },
      );
    }
    return null;
  }

  static ModeratedUser? user(String uid, Map<String, Object?> d) {
    if (d case {'displayName': final String name}) {
      final groupIds = d['groupIds'];
      return ModeratedUser(
        uid: uid,
        name: name,
        isBlocked: d['blocked'] == true,
        groupIds: groupIds is List
            ? groupIds.whereType<String>().toList()
            : const [],
      );
    }
    return null;
  }

  static AuditEntry? audit(Map<String, Object?> d) {
    if (d case {
      'action': final String action,
      'targetId': final String targetId,
      'actorUid': final String actorUid,
      'actorRole': final String actorRole,
      'at': final DateTime at,
    }) {
      final known = AuditAction.values.asNameMap()[action];
      if (known == null) return null;
      return AuditEntry(
        action: known,
        targetId: targetId,
        actorUid: actorUid,
        actorRole: actorRole,
        at: at,
        detail: d['detail'] is String ? d['detail']! as String : null,
      );
    }
    return null;
  }
}
