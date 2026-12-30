import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/lookup_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/admin_panel.dart';

void main() {
  final code = 'A' * 22;

  test('an invite, an id, or nothing', () {
    expect(LookupInput.parse(' $code ')!.inviteCode, code);
    expect(
      LookupInput.parse(
        'Join: https://x.web.app/join/$code thanks',
      )!.inviteCode,
      code,
    );
    expect(LookupInput.parse(' aB3 ')!.id, 'aB3');
    for (final bad in ['', ' ', 'two words', 'a/b', '..', 'x' * 129, 'রহিম']) {
      expect(LookupInput.parse(bad), isNull, reason: bad);
    }
  });

  test('audit entries lead to people and groups that still exist', () {
    Subject? of(AuditAction action) => AuditEntry(
      action: action,
      targetId: 'x',
      actorUid: 'a',
      actorRole: 'owner',
      at: DateTime(2027),
    ).subject;
    expect(of(AuditAction.blockUser), const PersonSubject('x'));
    expect(of(AuditAction.resetGroupName), const GroupSubject('x'));
    expect(of(AuditAction.deleteGroup), isNull);
    expect(of(AuditAction.sendMessage), isNull);
  });

  testWidgets('from an invite to the group, a member, and a block', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(375, 1400),
    );
    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tapText(tester, AdminText.find);
    }

    await tester.tap(find.byIcon(Icons.person_search_outlined));
    await tester.pumpAndSettle();
    expect(find.text(AdminText.blockedEmpty), findsOneWidget);

    await search('two words');
    expect(
      find.text(AdminText.lookupProblem(LookupState.invalid)!),
      findsOneWidget,
    );
    await search('nobody');
    expect(
      find.text(AdminText.lookupProblem(LookupState.notFound)!),
      findsOneWidget,
    );

    await search('https://x.web.app/join/$code');
    expect(find.text('Family'), findsOneWidget);
    await tapText(tester, 'Bad name');
    expect(find.text(AdminText.nameTitle), findsOneWidget);
    expect(find.text('bela'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);

    await tapText(tester, AdminText.block);
    await tapText(tester, AdminText.block);
    expect(store.docs['users/bela']!['blocked'], isTrue);
    expect(find.text(AdminText.isBlocked), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();
    await tapText(tester, AdminText.action(AuditAction.blockUser));
    expect(find.text(AdminText.nameTitle), findsOneWidget);
    expect(find.text(AdminText.isBlocked), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed search says so and can be repeated', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.moderator),
    );
    await tapText(tester, AdminText.users);
    await tester.enterText(find.byType(TextField), 'bela');
    store.nextReadFailure = const AppFailure(FailureType.noInternet);
    await tapText(tester, AdminText.find);
    expect(
      find.text(AdminText.lookupProblem(LookupState.offline)!),
      findsOneWidget,
    );
    await tapText(tester, AdminText.find);
    expect(find.text(AdminText.nameTitle), findsOneWidget);
  });
}
