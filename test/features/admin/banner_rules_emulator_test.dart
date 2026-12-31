import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_banner_repository.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';

const _boss = Staff(uid: 'boss', label: 'boss', role: StaffRole.owner);
const _mod = Staff(uid: 'mod', label: 'mod', role: StaffRole.moderator);

FirestoreBannerRepository _as(Staff s) =>
    FirestoreBannerRepository(EmulatorDocumentStore.staff(s.uid, s.role?.name));

/// The banner page's real writes against the real security rules.
void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('the banner against firestore.rules', skip: skip, () {
    setUp(EmulatorDocumentStore.clear);
    // The longest Bangla text the panel lets through.
    final banner = HomeBanner(
      bn: 'আ' * HomeBanner.maxLength,
      until: DateTime(2027, 1, 3),
    );

    test('queue, read, withdraw and take away', () async {
      final boss = _as(_boss);
      expect((await boss.board()).getOrThrow().request, isNull);
      (await boss.queue(_boss, banner)).getOrThrow();
      final request = (await boss.board()).getOrThrow().request!;
      expect(request.state, RequestState.queued);
      expect(request.banner.bn, banner.bn);
      expect(request.banner.until, banner.until);
      (await boss.withdraw(_boss)).getOrThrow();
      expect(await boss.withdraw(_boss), isA<Err<void>>());
      (await boss.queue(_boss, HomeBanner.none)).getOrThrow();
    });

    test('not for moderators', () async {
      expect(await _as(_mod).board(), isA<Err<BannerBoard>>());
      expect(await _as(_mod).queue(_mod, banner), isA<Err<void>>());
    });
  });
}
