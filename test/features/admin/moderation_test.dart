import 'dart:io';

import 'package:deensathi/features/admin/data/moderation_dto.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:flutter_test/flutter_test.dart';

Report _report(
  String id,
  ReportTarget target,
  int day, [
  ReportReason reason = ReportReason.name,
]) => Report(
  id: id,
  target: target,
  reason: reason,
  createdAt: DateTime(2027, 1, day),
);

void main() {
  test('roles come only from a known claim', () {
    expect(StaffRole.fromClaim('moderator'), StaffRole.moderator);
    for (final claim in ['admin', '', null, 1, true]) {
      expect(StaffRole.fromClaim(claim), isNull);
    }
    expect(StaffRole.values.where((r) => r.canModerate), [
      StaffRole.owner,
      StaffRole.moderator,
    ]);
    expect(StaffRole.values.where((r) => r.canReadAudit), [StaffRole.owner]);
  });

  test('the queue groups by target: most reports, then oldest, first', () {
    const bad = ReportTarget(groupId: 'g1', memberUid: 'chad');
    const old = ReportTarget(groupId: 'g1');
    const recent = ReportTarget(groupId: 'g2', memberUid: 'chad');
    final queue = ReportCase.queue([
      _report('r1', recent, 9),
      _report('r2', bad, 8, ReportReason.spam),
      _report('r3', old, 3),
      _report('r4', bad, 5),
      _report('r5', bad, 7),
    ]);
    expect([for (final c in queue) c.target], [bad, old, recent]);
    expect(queue.first.since, DateTime(2027, 1, 5));
    expect(queue.first.reasons, [
      (ReportReason.name, 2),
      (ReportReason.spam, 1),
    ]);
  });

  test('firestore.rules knows the same names and actions', () {
    final rules = File('firebase/firestore.rules').readAsStringSync();
    expect(
      rules,
      contains("function neutralUserName() { return '${NeutralNames.user}'; }"),
    );
    expect(
      rules,
      contains(
        "function neutralGroupName() { return '${NeutralNames.group}'; }",
      ),
    );
    for (final action in AuditAction.values) {
      if (action == AuditAction.publishSwitches) continue; // the job's
      expect(rules, contains("'${action.name}'"));
    }
  });

  test('documents that make no sense are skipped', () {
    final at = DateTime(2027);
    Map<String, Object?> doc(Map<String, Object?> target) => {
      'target': target,
      'reason': 'new reason',
      'createdAt': at,
    };
    final ok = ModerationDto.report(
      'r',
      doc({'type': 'member', 'groupId': 'g', 'uid': 'u'}),
    );
    expect(ok!.reason, ReportReason.other);
    expect(ok.target.id, 'g_u');
    expect(
      ModerationDto.report('r', doc({'type': 'member', 'groupId': 'g'})),
      isNull,
    );
    expect(ModerationDto.report('r', {}), isNull);
    expect(ModerationDto.group('g', {'name': 'x'}), isNull);
    expect(ModerationDto.user('u', {}), isNull);
    expect(ModerationDto.audit({'action': 'x'}), isNull);
  });
}
