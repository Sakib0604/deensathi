import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';

/// The two writes the rules want next to every action: the entry, and the
/// mark that tells them which entry it is.
abstract final class AuditWrites {
  static const String entries = 'admin/audit/entries';

  static List<DocWrite> of(Staff by, AuditAction action, String targetId) {
    final id = GroupInput.newInviteCode(); // 128 random bits
    return [
      DocCreate('$entries/$id', {
        'action': action.name,
        'targetId': targetId,
        'actorUid': by.uid,
        'actorRole': by.role?.name,
        'at': const ServerTime(),
      }),
      DocCreate('admin/staff/marks/${by.uid}', {'auditId': id}),
    ];
  }
}
