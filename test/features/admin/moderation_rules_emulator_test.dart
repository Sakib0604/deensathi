import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_moderation_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_switches_repository.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';
import '../../support/memory_document_store.dart';

const _mod = Staff(uid: 'mod', label: 'mod', role: StaffRole.moderator);
const _boss = Staff(uid: 'boss', label: 'boss', role: StaffRole.owner);

FirestoreModerationRepository _as(Staff s) => FirestoreModerationRepository(
  EmulatorDocumentStore.staff(s.uid, s.role?.name),
);

Map<String, Object?> _report(String by, String? uid) => {
  'target': {
    'type': uid == null ? 'group' : 'member',
    'groupId': 'g1',
    'uid': ?uid,
  },
  'reason': 'name',
  'reporterUid': by,
  'createdAt': DateTime(2027),
  'status': 'open',
};

/// The panel's real writes against the real security rules.
void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('moderation against firestore.rules', skip: skip, () {
    final mod = _as(_mod);

    setUp(() async {
      await EmulatorDocumentStore.clear();
      await const EmulatorDocumentStore(null).commit([
        DocCreate(
          'groups/g1',
          groupDoc(
            members: {'owner': 'Owner', 'bela': 'Bad', 'chad': 'Chad'},
            deadline: DateTime(2027, 3),
          ),
        ),
        DocCreate('inviteCodes/${'A' * 22}', const {'groupId': 'g1'}),
        // Their list still names a group that is gone.
        DocCreate('users/bela', userDoc('Bad', groups: ['g1', 'gone'])),
        DocCreate('reports/chad_g1_bela', _report('chad', 'bela')),
        DocCreate('reports/owner_g1_bela', _report('owner', 'bela')),
        DocCreate('reports/chad_g1_group', _report('chad', null)),
      ]);
    });

    test('block, unblock and close the reports', () async {
      final queue = ReportCase.queue((await mod.openReports()).getOrThrow());
      expect([for (final c in queue) c.reports.length], [2, 1]);

      (await mod.blockUser(_mod, 'bela')).getOrThrow();
      final group = (await mod.group('g1')).getOrThrow()!;
      expect(group.members['bela'], NeutralNames.user);
      final blocked = (await mod.blockedUsers()).getOrThrow();
      expect(blocked.single.uid, 'bela');
      expect(blocked.single.hasNeutralName, isTrue);

      (await mod.unblockUser(_mod, 'bela')).getOrThrow();
      expect((await mod.blockedUsers()).getOrThrow(), isEmpty);

      (await mod.close(_mod, queue[0], dismissed: false)).getOrThrow();
      (await mod.close(_mod, queue[1], dismissed: true)).getOrThrow();
      expect((await mod.openReports()).getOrThrow(), isEmpty);

      final log = (await _as(_boss).auditLog()).getOrThrow();
      expect(
        [for (final e in log) e.action],
        [
          AuditAction.dismissReports,
          AuditAction.resolveReports,
          AuditAction.unblockUser,
          AuditAction.blockUser,
        ],
      );
      expect(log.last.actorRole, 'moderator');
    });

    test('reset names, delete the group', () async {
      (await mod.resetUserName(_mod, 'bela')).getOrThrow();
      (await mod.resetGroupName(_mod, 'g1')).getOrThrow();
      final group = (await mod.group('g1')).getOrThrow()!;
      expect(group.hasNeutralName, isTrue);
      expect(group.members['bela'], NeutralNames.user);

      (await mod.deleteGroup(_mod, 'g1')).getOrThrow();
      expect((await mod.group('g1')).getOrThrow(), isNull);
      expect((await mod.user('bela')).getOrThrow()!.isBlocked, isFalse);
    });

    test('find by invite or id, not for reviewers', () async {
      Future<Result<Subject?>> find(Staff s, String text) =>
          _as(s).find(LookupInput.parse(text)!);
      expect(
        (await find(_mod, 'https://x.y/join/${'A' * 22}')).getOrThrow(),
        const GroupSubject('g1'),
      );
      expect((await find(_mod, 'B' * 22)).getOrThrow(), isNull);
      expect(
        (await find(_mod, 'bela')).getOrThrow(),
        const PersonSubject('bela'),
      );
      expect((await find(_mod, 'g1')).getOrThrow(), const GroupSubject('g1'));
      expect((await find(_mod, 'nobody')).getOrThrow(), isNull);
      const reviewer = Staff(uid: 'r', label: 'r', role: StaffRole.reviewer);
      for (final text in ['A' * 22, 'bela']) {
        expect(await find(reviewer, text), isA<Err<Subject?>>());
      }
    });

    test('switches: queue, withdraw, and stop everything', () async {
      await const EmulatorDocumentStore(null).commit([
        const DocCreate('config/flags', {
          'feature_group_khatm': true,
          'emergency_online_off': false,
        }),
      ]);
      const store = EmulatorDocumentStore.staff('boss', 'owner');
      const switches = FirestoreSwitchesRepository(store);
      final wanted = SwitchValues.builtIn().set(
        FeatureSwitch.groupKhatm,
        SwitchPlatform.android,
        20,
      );
      (await switches.queue(_boss, wanted)).getOrThrow();
      var board = (await switches.board()).getOrThrow();
      expect(board.isQueued, isTrue);
      expect(board.shown.changesTo(wanted), isEmpty);
      expect(board.isOnlineOff, isFalse);

      (await switches.withdraw(_boss)).getOrThrow();
      (await switches.setOnlineOff(_boss, isOff: true)).getOrThrow();
      board = (await switches.board()).getOrThrow();
      expect(board.request!.state, RequestState.withdrawn);
      expect(board.isOnlineOff, isTrue);
      expect(board.isAppBehind, isTrue);

      const helper = FirestoreSwitchesRepository(
        EmulatorDocumentStore.staff('mod', 'moderator'),
      );
      expect(await helper.board(), isA<Err<SwitchBoard>>());
      expect(await helper.queue(_mod, wanted), isA<Err<void>>());
    });

    test('not for reviewers, and the log not for moderators', () async {
      const reviewer = Staff(uid: 'r', label: 'r', role: StaffRole.reviewer);
      for (final result in <Result<Object?>>[
        await _as(reviewer).openReports(),
        await _as(reviewer).resetGroupName(reviewer, 'g1'),
        await mod.auditLog(),
        await mod.resetGroupName(_boss, 'g1'), // in someone else's name
      ]) {
        expect((result as Err).failure.type, FailureType.forbidden);
      }
    });
  });
}
