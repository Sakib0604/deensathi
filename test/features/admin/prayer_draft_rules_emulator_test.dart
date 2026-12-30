import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_prayer_draft_repository.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';

const _boss = Staff(uid: 'boss', label: 'boss', role: StaffRole.owner);
const _rev = Staff(uid: 'rev', label: 'rev', role: StaffRole.reviewer);
const _mod = Staff(uid: 'mod', label: 'mod', role: StaffRole.moderator);

FirestorePrayerDraftRepository _as(Staff s) => FirestorePrayerDraftRepository(
  EmulatorDocumentStore.staff(s.uid, s.role?.name),
);

/// The prayer-times page's real writes against the real security rules.
void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('prayer times against firestore.rules', skip: skip, () {
    setUp(EmulatorDocumentStore.clear);
    final values = const PrayerValues()
        .set('dhaka', Prayer.fajr, -1)
        .withRamadanStart(DateTime(2027, 2, 9));

    Future<PrayerDraft> draft() async =>
        (await _as(_rev).board()).getOrThrow().draft!;

    test('draft, approve by someone else, withdraw', () async {
      (await _as(_boss).submit(_boss, values)).getOrThrow();
      final first = await draft();
      expect(first.values.isSameAs(values), isTrue);
      expect(
        await _as(_boss).decide(_boss, first, approved: true),
        isA<Err<void>>(),
      );
      (await _as(_rev).decide(_rev, first, approved: true)).getOrThrow();
      expect((await draft()).state, DraftState.approved);
      (await _as(_boss).withdraw(_boss, first)).getOrThrow();
      expect((await draft()).state, DraftState.withdrawn);
    });

    test('a draft replaced since it was read is not approved', () async {
      (await _as(_boss).submit(_boss, values)).getOrThrow();
      final seen = await draft();
      final other = values.set('dhaka', Prayer.fajr, 5);
      (await _as(_boss).submit(_boss, other)).getOrThrow();
      expect(
        await _as(_rev).decide(_rev, seen, approved: true),
        isA<Err<void>>(),
      );
      (await _as(
        _rev,
      ).decide(_rev, await draft(), approved: false)).getOrThrow();
      expect((await draft()).state, DraftState.rejected);
    });

    test('not for moderators; reviewers write no drafts', () async {
      expect(await _as(_mod).board(), isA<Err<PrayerBoard>>());
      expect(await _as(_mod).submit(_mod, values), isA<Err<void>>());
      expect(await _as(_rev).submit(_rev, values), isA<Err<void>>());
    });
  });
}
