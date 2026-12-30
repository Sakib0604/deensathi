import 'dart:convert';
import 'dart:io';

import 'package:deensathi/features/khatm/domain/quran_pages.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks on the bundled Quran data (built by tool/quran/build_quran.py).
/// Byte-for-byte comparison with the sources is the script's `verify` step.
void main() {
  Object? read(String path) => jsonDecode(File(path).readAsStringSync());
  final index = read('assets/quran/index.json')! as Map<String, dynamic>;
  final surahs = (index['surahs'] as List).cast<Map<String, dynamic>>();
  const keys = ['bengali_zakaria', 'bengali_rwwad', 'english_saheeh'];
  String file(int id) => '${id.toString().padLeft(3, '0')}.json';

  test('114 surahs, 6,236 ayahs; every translation file lines up', () {
    expect(surahs, hasLength(114));
    var total = 0;
    for (final s in surahs) {
      final id = s['id'] as int;
      final count = s['ayahs'] as int;
      final ar = (read('assets/quran/ar/${file(id)}')! as Map)['ayahs'] as List;
      expect(ar, hasLength(count), reason: 'surah $id');
      for (final key in keys) {
        expect(read('assets/quran/tr/$key/${file(id)}'), hasLength(count));
        expect(read('assets/quran/fn/$key/${file(id)}'), hasLength(count));
      }
      expect((s['name_bn'] as String).trim(), isNotEmpty);
      total += count;
    }
    expect(total, 6236);
  });

  test('translations carry a version for the Sources screen', () {
    final translations = (index['translations'] as List)
        .cast<Map<String, dynamic>>();
    expect(translations.map((t) => t['key']), keys);
    for (final t in translations) {
      expect(t['version'], matches(RegExp(r'^\d+\.\d+\.\d+$')));
    }
  });

  test('Khatm planner juz pages match Tanzil metadata', () {
    final starts = (index['juz_starts'] as List)
        .map((j) => (j as Map<String, dynamic>)['page'] as int)
        .toList();
    expect(starts, QuranPages.juzStartPages);
  });
}
