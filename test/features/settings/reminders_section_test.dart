import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/settings/presentation/screens/battery_help_screen.dart';
import 'package:deensathi/features/settings/presentation/widgets/reminders_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

Future<InMemoryReminderSettingsRepository> _pump(
  WidgetTester tester,
  FakeNotificationService service, {
  bool enabled = false,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(375, 667);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final repo = InMemoryReminderSettingsRepository();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(
      DateTime(2027, 2, 9),
      notifications: service,
      remindersEnabled: enabled,
      reminders: repo,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides!,
      child: MaterialApp(
        locale: const Locale('bn'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: ListView(children: const [RemindersSection()])),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

bool _on(WidgetTester tester, int index) =>
    tester.widgetList<Switch>(find.byType(Switch)).elementAt(index).value;

void main() {
  testWidgets('never allowed: switches off; turning one on asks first', (
    tester,
  ) async {
    final service = FakeNotificationService();
    final repo = await _pump(tester, service);
    expect(find.text('সেহরির রিমাইন্ডার'), findsOneWidget);
    expect(find.text('শেষ সময়ের ৩০ মিনিট আগে'), findsOneWidget);
    expect(
      [_on(tester, 0), _on(tester, 1), _on(tester, 2)],
      [false, false, false],
    );

    await tester.tap(find.text('ইফতারের রিমাইন্ডার'));
    await tester.pumpAndSettle();
    expect(service.permissionRequests, 1);
    expect(repo.settings, const ReminderSettings(sehri: false, prayers: false));
    expect([_on(tester, 0), _on(tester, 1)], [false, true]);
  });

  testWidgets('permission refused: stays off and says why', (tester) async {
    await _pump(tester, FakeNotificationService(grants: false));
    await tester.tap(find.text('সেহরির রিমাইন্ডার'));
    await tester.pumpAndSettle();
    expect(_on(tester, 0), isFalse);
    expect(find.textContaining('অনুমতি দেওয়া হয়নি'), findsOneWidget);
  });

  testWidgets('exact alarms missing: notice with Allow; battery help link', (
    tester,
  ) async {
    final service = FakeNotificationService(exact: false);
    await _pump(tester, service, enabled: true);
    expect(find.textContaining('অ্যালার্ম ও রিমাইন্ডার'), findsOneWidget);
    expect(find.text('ঠিক করার নিয়ম দেখুন'), findsOneWidget);
    await tester.tap(find.text('অনুমতি দিন'));
    await tester.pumpAndSettle();
    expect(service.exactRequests, 1);
    expect(find.textContaining('অ্যালার্ম ও রিমাইন্ডার'), findsNothing);
  });

  testWidgets('web: no reminder section', (tester) async {
    await _pump(tester, FakeNotificationService(isSupported: false));
    expect(find.text('রিমাইন্ডার'), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('survives 200% text', (tester) async {
    await _pump(
      tester,
      FakeNotificationService(exact: false),
      enabled: true,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('battery help lists the steps (iPhone SE, 200% text)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('bn'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BatteryHelpScreen(),
      ),
    );
    expect(find.text('রিমাইন্ডার ঠিকমতো পেতে'), findsOneWidget);
    expect(find.textContaining('ব্যাটারি বাঁচাতে'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
