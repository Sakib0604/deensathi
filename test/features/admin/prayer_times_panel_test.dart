import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/admin_panel.dart';

const _draft = 'admin/prayerTimes';

Map<String, Object?> _values(int fajr, [String start = '']) => {
  'offsets': {
    'dhaka': {'fajr': fajr},
  },
  'ramadanStart': start,
};

Map<String, Object?> _doc(String state, {String by = 'boss'}) => {
  'values': _values(-2, '2027-02-09'),
  'draftId': 'draft-one-0123456789',
  'state': state,
  'byUid': by,
  'at': DateTime(2027),
};

void main() {
  testWidgets('the owner corrects a district and sends it for approval', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(1280, 2000),
    );
    await tapText(tester, AdminText.prayerTimes);
    expect(find.text(PrayerDraftText.neverPublished), findsOneWidget);
    await tapText(tester, PrayerDraftText.day(DateTime(2027, 2, 9)));
    await tapText(tester, 'Dhaka');

    final earlier = find.byIcon(Icons.remove_rounded).first; // Fajr
    expect(find.text(PrayerDraftText.minutes(-1)), findsNothing);
    for (var i = 0; i < 7; i++) {
      await tester.tap(earlier, warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    expect(find.text(PrayerDraftText.minutes(-5)), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Fajr 0 → −5'), findsOneWidget);
    expect(find.text(PrayerDraftText.changed), findsOneWidget);

    await tapText(tester, PrayerDraftText.submit);
    expect(store.commits, 0);
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await tapText(tester, PrayerDraftText.submit);
    expect(find.text(AdminText.failed), findsOneWidget);
    expect(find.text('Fajr 0 → −5'), findsOneWidget); // still here to retry
    ScaffoldMessenger.of(
      tester.element(find.text(PrayerDraftText.intro)),
    ).clearSnackBars();
    await tester.pumpAndSettle();

    await tapText(tester, PrayerDraftText.submit);
    await tapText(tester, PrayerDraftText.submit);
    expect(store.docs[_draft]!['state'], 'draft');
    expect(store.docs[_draft]!['values'], _values(-5, '2027-02-09'));
    expect(find.text(PrayerDraftText.waitingOwn), findsOneWidget);
    expect(find.text(PrayerDraftText.approve), findsNothing);

    await tapText(tester, PrayerDraftText.withdraw);
    expect(store.docs[_draft]!['state'], 'withdrawn');
    expect(find.text(PrayerDraftText.waitingTitle), findsNothing);
  });

  testWidgets('a reviewer sees only prayer times, compares and approves', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.reviewer),
      size: const Size(375, 1600),
      docs: {
        _draft: _doc('draft'),
        'admin/prayerTimesLive': {'values': _values(1), 'at': DateTime(2027)},
      },
    );
    expect(find.text(AdminText.reports), findsNothing);
    expect(find.text(PrayerDraftText.withdraw), findsNothing);
    expect(find.text('Fajr +1 → −2'), findsOneWidget);

    await tapText(tester, 'Dhaka');
    // Calculated, live and new side by side.
    expect(find.textContaining('Live now'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsNothing); // read only
    expect(
      find.text(PrayerDraftText.day(DateTime(2027, 2, 9))),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(
      find.text(PrayerDraftText.day(DateTime(2027, 2, 10))),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, PrayerDraftText.approve);
    expect(store.commits, 0);
    await tapText(tester, PrayerDraftText.approve);
    expect(store.docs[_draft]!['state'], 'approved');
    expect(store.docs[_draft]!['reviewedBy'], 'mod');
    expect(find.text(PrayerDraftText.approvedTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a reviewer rejects', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.reviewer),
      docs: {_draft: _doc('draft')},
    );
    await tapText(tester, PrayerDraftText.reject);
    expect(store.docs[_draft]!['state'], 'rejected');
    expect(find.text(PrayerDraftText.rejectedTitle), findsOneWidget);
  });

  testWidgets('the previous times come back as a new draft', (tester) async {
    await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      docs: {
        _draft: _doc('published'),
        'admin/prayerTimesLive': {
          'values': _values(-2),
          'previous': _values(1),
          'at': DateTime(2027),
        },
      },
    );
    await tapText(tester, AdminText.prayerTimes);
    await tapText(tester, PrayerDraftText.goBack);
    expect(find.text('Fajr −2 → +1'), findsOneWidget);
    expect(find.text(PrayerDraftText.submit), findsOneWidget);
    await tapText(tester, PrayerDraftText.discard);
    expect(find.text(PrayerDraftText.submit), findsNothing);
  });

  testWidgets('a draft being published can no longer be withdrawn', (
    tester,
  ) async {
    await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      docs: {_draft: _doc('publishing')},
    );
    await tapText(tester, AdminText.prayerTimes);
    expect(find.text(PrayerDraftText.publishingTitle), findsOneWidget);
    expect(find.text(PrayerDraftText.withdraw), findsNothing);
  });

  testWidgets('a district opened by its address shows its times', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/prayer-times/bogura';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await pumpAdmin(tester, staffMember(StaffRole.owner));
    expect(find.text('Bogura'), findsOneWidget);
    expect(find.textContaining('Calculated'), findsNWidgets(6));
  });
}
