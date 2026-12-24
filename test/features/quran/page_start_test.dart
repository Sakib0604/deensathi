import 'package:deensathi/features/quran/data/repositories/asset_quran_repository.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  final repository = diskQuranRepository();
  Future<AyahRef> start(int page) async =>
      (await repository.pageStart(page)).getOrThrow();

  test(
    'first page, a page inside a surah, and one that opens a surah',
    () async {
      expect(await start(1), const AyahRef(1, 1));
      expect(await start(2), const AyahRef(2, 1));
      expect(await start(3), const AyahRef(2, 6));
      expect(await start(50), const AyahRef(3, 1));
      expect(await start(604), const AyahRef(112, 1));
    },
  );

  test('out-of-range pages are clamped', () async {
    expect(await start(0), await start(1));
    expect(await start(9999), await start(AssetQuranRepository.pageCount));
  });

  test('every page matches the first ayah with that page number', () async {
    final index = (await repository.index()).getOrThrow();
    final expected = <int, AyahRef>{};
    for (final info in index.surahs) {
      final text = (await repository.surah(info.id)).getOrThrow();
      for (final ayah in text.ayahs) {
        expected.putIfAbsent(ayah.page, () => AyahRef(info.id, ayah.number));
      }
    }
    expect(expected, hasLength(AssetQuranRepository.pageCount));
    for (final MapEntry(key: page, value: ref) in expected.entries) {
      expect(await start(page), ref, reason: 'page $page');
    }
  });
}
