import 'dart:io';

import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/duas/data/dua_providers.dart';
import 'package:deensathi/features/duas/data/repositories/asset_dua_repository.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:deensathi/features/duas/domain/repositories/dua_repository.dart';
import 'package:deensathi/features/duas/presentation/screens/duas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Loaded implements DuaRepository {
  _Loaded(this.duas);

  final List<Dua> duas;

  @override
  Future<Result<List<Dua>>> allDuas() async => Ok(duas);
}

Future<void> _pump(
  WidgetTester tester, {
  String language = 'bn',
  Map<String, String> remote = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final duas = await tester.runAsync(
    () async => (await AssetDuaRepository(
      loadJson: () => File(AssetDuaRepository.assetPath).readAsString(),
    ).allDuas()).getOrThrow(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        duaRepositoryProvider.overrideWithValue(_Loaded(duas!)),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const DuasScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the iftar dua; another dua opens from the list', (
    tester,
  ) async {
    await _pump(tester, size: const Size(375, 667));
    expect(find.text('ইফতারের দোয়া'), findsOneWidget);
    expect(find.text('সূত্র: সুনান আবু দাউদ, ২৩৫৭'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('লাইলাতুল কদরের দোয়া'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('লাইলাতুল কদরের দোয়া'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('লাইলাতুল কদরের দোয়া'));
    await tester.pumpAndSettle();
    expect(find.text('সূত্র: জামে আত-তিরমিযী, ৩৫১৩'), findsOneWidget);
    // Now the iftar dua is in the list below.
    expect(find.text('ইফতারের দোয়া', skipOffstage: false), findsOneWidget);
  });

  testWidgets('sections switch the open dua', (tester) async {
    await _pump(tester, language: 'en');
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('If you forgot Bismillah before eating'), findsOneWidget);
    expect(find.text('Dua at iftar'), findsNothing);
  });

  testWidgets('copy puts the dua on the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester);
    await tester.ensureVisible(find.text('কপি করুন'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('কপি করুন'));
    await tester.pump();
    expect(copied, startsWith('ইফতারের দোয়া\n\nذَهَبَ'));
    expect(copied, endsWith('সূত্র: সুনান আবু দাউদ, ২৩৫৭'));
    expect(find.text('দোয়াটি কপি হয়েছে'), findsOneWidget);
  });

  testWidgets('survives 200% text on a small phone', (tester) async {
    await _pump(tester, size: const Size(375, 667), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switched off shows the off message', (tester) async {
    await _pump(
      tester,
      remote: {...AppFlags.defaultValues, FlagKeys.duas: 'false'},
    );
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
  });
}
