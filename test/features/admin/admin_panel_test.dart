import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/admin_panel.dart';

void main() {
  testWidgets('signed out: only a sign-in button', (tester) async {
    final (_, auth) = await pumpAdmin(tester, null);
    expect(find.text(AdminText.reports), findsNothing);
    auth.signInResult = const Err(AppFailure(FailureType.unknown));
    await tapText(tester, AdminText.signIn);
    expect(find.text(AdminText.signInFailed), findsOneWidget);
  });

  testWidgets('no role: told so, and can check again', (tester) async {
    final (_, auth) = await pumpAdmin(tester, staffMember(null));
    expect(find.text(AdminText.noRoleTitle), findsOneWidget);
    expect(find.text(AdminText.reports), findsNothing);
    auth.staff = staffMember(StaffRole.moderator);
    await tapText(tester, AdminText.checkAgain);
    expect(find.text(AdminText.reports), findsWidgets);
  });

  for (final role in StaffRole.values) {
    testWidgets('a ${role.name} sees whose account it is, on a phone too', (
      tester,
    ) async {
      final (_, auth) = await pumpAdmin(
        tester,
        staffMember(role),
        size: const Size(375, 667),
      );
      final account = find.text(
        AdminText.signedInAs('helper@example.com', role),
      );
      expect(account, findsOneWidget);
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(account, findsNothing);
      expect(find.text(AdminText.signIn), findsOneWidget);
    });
  }

  testWidgets('moderators have no prayer times', (tester) async {
    await pumpAdmin(tester, staffMember(StaffRole.moderator));
    expect(find.text(AdminText.prayerTimes), findsNothing);
  });

  testWidgets('a moderator blocks someone and closes the reports', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.moderator),
    );
    expect(find.text(AdminText.audit), findsNothing);
    expect(find.text(AdminText.staging), findsOneWidget);

    await tapText(tester, AdminText.aPerson);
    expect(find.text('Bad name'), findsNWidgets(2)); // person, and in the group
    await tapText(tester, AdminText.block);
    expect(find.text(AdminText.blockBody), findsOneWidget);
    expect(store.commits, 0);
    await tapText(tester, AdminText.block);
    expect(store.docs['users/bela']!['blocked'], isTrue);
    expect(find.text('Bad name'), findsNothing);
    expect(find.text(AdminText.resetUserName), findsNothing);
    expect(find.text(AdminText.unblock), findsOneWidget);

    await tapText(tester, AdminText.resolve);
    expect(store.docs['reports/owner_g1_bela']!['status'], 'resolved');
    expect(store.docs['reports/chad_g1_group']!['status'], 'open');
    expect(find.text(AdminText.aPerson), findsNothing);
    expect(find.text(AdminText.aGroup), findsOneWidget);

    await tapText(tester, AdminText.users);
    expect(find.text('bela'), findsOneWidget);
  });

  testWidgets('a refused action says so and changes nothing', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.moderator),
    );
    await tapText(tester, AdminText.aGroup);
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await tapText(tester, AdminText.deleteGroup);
    await tapText(tester, AdminText.deleteGroup);
    expect(find.text(AdminText.failed), findsOneWidget);
    expect(store.docs, contains('groups/g1'));
  });

  testWidgets('the owner reads the audit log; it fits a phone', (tester) async {
    final (store, auth) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(375, 667),
    );
    await tapText(tester, AdminText.aGroup);
    await tapText(tester, AdminText.deleteGroup);
    await tapText(tester, AdminText.deleteGroup);
    expect(store.docs, isNot(contains('groups/g1')));
    expect(find.text(AdminText.groupGone), findsOneWidget);
    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();
    expect(
      find.text(AdminText.action(AuditAction.deleteGroup)),
      findsOneWidget,
    );
    expect(find.textContaining('You · '), findsOneWidget);
    expect(tester.takeException(), isNull);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text(AdminText.signIn), findsOneWidget);
  });

  testWidgets('switches are for the owner only', (tester) async {
    await pumpAdmin(tester, staffMember(StaffRole.moderator));
    expect(find.text(AdminText.switches), findsNothing);
  });

  testWidgets('the owner queues a change and withdraws it', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(1280, 2400),
    );
    await tapText(tester, AdminText.switches);
    expect(find.text(SwitchesText.neverPublished), findsOneWidget);
    expect(find.text(SwitchesText.stop), findsNothing);

    await tester.tap(find.text('20%').first);
    await tester.pumpAndSettle();
    await tapText(tester, SwitchesText.queue(1));
    expect(find.text('Group Khatm, Android app: Off → 20%'), findsOneWidget);
    await tapText(tester, SwitchesText.queueAction);
    final request = store.docs['admin/switches']!;
    expect(request['state'], 'queued');
    expect((request['values']! as Map)['feature_group_khatm'], {
      'android': 20,
      'web': 0,
    });
    expect(find.text(SwitchesText.queuedTitle), findsOneWidget);

    // Waiting: nothing moves until it is withdrawn.
    await tester.tap(find.text('50%').first);
    await tester.pumpAndSettle();
    expect(find.text(SwitchesText.queue(1)), findsNothing);
    await tapText(tester, SwitchesText.withdraw);
    expect(store.docs['admin/switches']!['state'], 'withdrawn');
    expect(find.text(SwitchesText.queuedTitle), findsNothing);
  });

  testWidgets('stop everything online; the old values can come back', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(375, 2800),
    );
    final on = SwitchValues.builtIn();
    store.docs.addAll({
      'config/flags': {
        'feature_group_khatm': true,
        'emergency_online_off': false,
      },
      'admin/switchesLive': {
        'values': on.set(FeatureSwitch.duas, SwitchPlatform.web, 0).toJson(),
        'previous': on.toJson(),
        'at': DateTime(2027),
        'emergencyOff': false,
      },
      'admin/switches': {
        'values': on.toJson(),
        'state': 'refused',
        'refusal': 'Because.',
        'at': DateTime(2027),
      },
    });
    await tester.tap(find.byIcon(Icons.toggle_on_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Because.'), findsOneWidget);
    await tapText(tester, SwitchesText.goBack);
    expect(find.text(SwitchesText.queue(1)), findsOneWidget);
    await tapText(tester, SwitchesText.discard);
    expect(find.text(SwitchesText.queue(1)), findsNothing);

    await tapText(tester, SwitchesText.stop);
    expect(store.commits, 0);
    await tapText(tester, SwitchesText.stop);
    expect(store.docs['config/flags']!['emergency_online_off'], isTrue);
    expect(find.text(SwitchesText.onlineStopped), findsOneWidget);
    expect(find.text(SwitchesText.onlineBehind), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
