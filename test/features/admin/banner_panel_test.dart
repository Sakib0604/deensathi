import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/banner_text.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/admin_panel.dart';

const _request = 'admin/banner';

Map<String, Object?> _live(String until) => {
  'bn': 'পুরোনো',
  'en': '',
  'until': until,
  'at': DateTime(2026, 12, 29),
};

void main() {
  testWidgets('the banner is for the owner only', (tester) async {
    await pumpAdmin(tester, staffMember(StaffRole.moderator));
    expect(find.text(AdminText.banner), findsNothing);
  });

  // The panel's test day is 30 December 2026.
  testWidgets('the owner writes, queues and withdraws', (tester) async {
    final (store, _) = await pumpAdmin(tester, staffMember(StaffRole.owner));
    await tapText(tester, AdminText.banner);
    expect(find.text(BannerText.nowNone), findsOneWidget);

    await tapText(tester, BannerText.queue); // no text yet: does nothing
    expect(find.text(BannerText.queueTitle), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'ক' * 201);
    await tester.pumpAndSettle();
    expect(find.text(BannerText.tooLong), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, ' ঈদ মোবারক ');
    await tapText(tester, BannerText.duration(3));
    await tapText(tester, BannerText.queue);
    expect(find.textContaining(BannerText.replaces), findsNothing);
    await tapText(tester, BannerText.queue);
    final request = store.docs[_request]!;
    expect(request['state'], 'queued');
    expect(request['bn'], 'ঈদ মোবারক');
    expect(request['en'], '');
    expect(request['until'], '2027-01-02');
    expect(find.byType(TextField), findsNothing);

    await tapText(tester, SwitchesText.withdraw);
    expect(store.docs[_request]!['state'], 'withdrawn');
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('takes away what is on Home now', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      docs: {'admin/bannerLive': _live('2026-12-30')},
      size: const Size(375, 1800),
    );
    await tester.tap(find.byIcon(Icons.view_day_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Bangla: পুরোনো'), findsOneWidget);
    await tapText(tester, BannerText.remove);
    await tapText(tester, BannerText.remove);
    expect(store.docs[_request]!['bn'], '');
    expect(store.docs[_request]!['until'], '');
    expect(find.text(BannerText.lines(HomeBanner.none).single), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one that is over is not on Home; a refusal is explained', (
    tester,
  ) async {
    await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      docs: {
        'admin/bannerLive': _live('2026-12-29'),
        _request: {
          ..._live(''),
          'state': 'refused',
          'byUid': 'mod',
          'refusal': 'Because.',
        },
      },
    );
    await tapText(tester, AdminText.banner);
    expect(find.text(BannerText.nowNone), findsOneWidget);
    expect(find.text('Because.'), findsOneWidget);
  });
}
