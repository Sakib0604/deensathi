import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_push_repository.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';

const _boss = Staff(uid: 'boss', label: 'boss', role: StaffRole.owner);
const _mod = Staff(uid: 'mod', label: 'mod', role: StaffRole.moderator);

FirestorePushRepository _as(Staff s) =>
    FirestorePushRepository(EmulatorDocumentStore.staff(s.uid, s.role?.name));

/// The messages page's real writes against the real security rules.
void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('messages against firestore.rules', skip: skip, () {
    setUp(EmulatorDocumentStore.clear);
    // The longest Bangla text the panel lets through.
    final message = PushMessageDraft(
      texts: {
        PushLanguage.bn: PushText(
          title: 'আ' * PushText.maxTitle,
          body: 'আ' * PushText.maxBody,
        ),
      },
      screen: PushScreen.duas,
    );

    test('queue, read and withdraw', () async {
      expect((await _as(_boss).latest()).getOrThrow(), isNull);
      (await _as(_boss).queue(_boss, message)).getOrThrow();
      final latest = (await _as(_boss).latest()).getOrThrow()!;
      expect(latest.state, PushState.queued);
      expect(latest.message.screen, PushScreen.duas);
      expect(latest.message.texts.keys, [PushLanguage.bn]);
      (await _as(_boss).withdraw(_boss)).getOrThrow();
      expect(await _as(_boss).withdraw(_boss), isA<Err<void>>());
      (await _as(_boss).queue(_boss, message)).getOrThrow();
    });

    test('not for moderators', () async {
      expect(await _as(_mod).latest(), isA<Err<PushRequest?>>());
      expect(await _as(_mod).queue(_mod, message), isA<Err<void>>());
    });
  });
}
