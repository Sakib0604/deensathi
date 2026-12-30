import 'dart:async';

import 'package:deensathi/app/admin/admin_app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/staff_auth_repository.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_document_store.dart';

class _FakeStaffAuth implements StaffAuthRepository {
  _FakeStaffAuth(this.staff);

  Staff? staff;
  Result<void> signInResult = const Ok(null);
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Staff?> watch() async* {
    yield staff;
    await for (final _ in _changes.stream) {
      yield staff;
    }
  }

  @override
  Future<Result<void>> signIn() async => signInResult;

  @override
  Future<Result<void>> signOut() async {
    staff = null;
    _changes.add(null);
    return const Ok(null);
  }
}

Staff _staff(StaffRole? role) =>
    Staff(uid: 'mod', label: 'helper@example.com', role: role);

Future<(MemoryDocumentStore, _FakeStaffAuth)> _pump(
  WidgetTester tester,
  Staff? staff, {
  Size size = const Size(1280, 1400),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemoryDocumentStore(FakeAuthRepository(), isStaff: true);
  Map<String, Object?> report(String by, String? uid) => {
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
  store.docs.addAll({
    'groups/g1': groupDoc(
      members: {'owner': 'Owner', 'bela': 'Bad name', 'chad': 'Chad'},
      deadline: DateTime(2027, 3),
      name: 'Family',
    ),
    'inviteCodes/${'A' * 22}': {'groupId': 'g1'},
    'users/bela': userDoc('Bad name', groups: ['g1']),
    'reports/owner_g1_bela': report('owner', 'bela'),
    'reports/chad_g1_bela': report('chad', 'bela'),
    'reports/chad_g1_group': report('chad', null),
  });
  final auth = _FakeStaffAuth(staff);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            flavor: AppFlavor.staging,
            apiBaseUrl: '',
            webBaseUrl: '',
          ),
        ),
        documentStoreProvider.overrideWithValue(store),
        staffAuthRepositoryProvider.overrideWithValue(auth),
      ],
      child: const AdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (store, auth);
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out: only a sign-in button', (tester) async {
    final (_, auth) = await _pump(tester, null);
    expect(find.text(AdminText.reports), findsNothing);
    auth.signInResult = const Err(AppFailure(FailureType.unknown));
    await _tap(tester, AdminText.signIn);
    expect(find.text(AdminText.signInFailed), findsOneWidget);
  });

  testWidgets('no role: told so, and can check again', (tester) async {
    final (_, auth) = await _pump(tester, _staff(null));
    expect(find.text(AdminText.noRoleTitle), findsOneWidget);
    expect(find.text(AdminText.reports), findsNothing);
    auth.staff = _staff(StaffRole.moderator);
    await _tap(tester, AdminText.checkAgain);
    expect(find.text(AdminText.reports), findsWidgets);
  });

  testWidgets('a reviewer has nothing to do yet', (tester) async {
    await _pump(tester, _staff(StaffRole.reviewer));
    expect(find.text(AdminText.nothingYetTitle), findsOneWidget);
    expect(find.text(AdminText.reports), findsNothing);
  });

  testWidgets('a moderator blocks someone and closes the reports', (
    tester,
  ) async {
    final (store, _) = await _pump(tester, _staff(StaffRole.moderator));
    expect(find.text(AdminText.audit), findsNothing);
    expect(find.text(AdminText.staging), findsOneWidget);

    await _tap(tester, AdminText.aPerson);
    expect(find.text('Bad name'), findsNWidgets(2)); // person, and in the group
    await _tap(tester, AdminText.block);
    expect(find.text(AdminText.blockBody), findsOneWidget);
    expect(store.commits, 0);
    await _tap(tester, AdminText.block);
    expect(store.docs['users/bela']!['blocked'], isTrue);
    expect(find.text('Bad name'), findsNothing);
    expect(find.text(AdminText.resetUserName), findsNothing);
    expect(find.text(AdminText.unblock), findsOneWidget);

    await _tap(tester, AdminText.resolve);
    expect(store.docs['reports/owner_g1_bela']!['status'], 'resolved');
    expect(store.docs['reports/chad_g1_group']!['status'], 'open');
    expect(find.text(AdminText.aPerson), findsNothing);
    expect(find.text(AdminText.aGroup), findsOneWidget);

    await _tap(tester, AdminText.blocked);
    expect(find.text('bela'), findsOneWidget);
  });

  testWidgets('a refused action says so and changes nothing', (tester) async {
    final (store, _) = await _pump(tester, _staff(StaffRole.moderator));
    await _tap(tester, AdminText.aGroup);
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await _tap(tester, AdminText.deleteGroup);
    await _tap(tester, AdminText.deleteGroup);
    expect(find.text(AdminText.failed), findsOneWidget);
    expect(store.docs, contains('groups/g1'));
  });

  testWidgets('the owner reads the audit log; it fits a phone', (tester) async {
    final (store, auth) = await _pump(
      tester,
      _staff(StaffRole.owner),
      size: const Size(375, 667),
    );
    await _tap(tester, AdminText.aGroup);
    await _tap(tester, AdminText.deleteGroup);
    await _tap(tester, AdminText.deleteGroup);
    expect(store.docs, isNot(contains('groups/g1')));
    expect(find.text(AdminText.groupGone), findsOneWidget);
    await _tap(tester, AdminText.audit);
    expect(
      find.text(AdminText.action(ModerationAction.deleteGroup)),
      findsOneWidget,
    );
    expect(find.textContaining('You · '), findsOneWidget);
    expect(tester.takeException(), isNull);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text(AdminText.signIn), findsOneWidget);
  });
}
