import 'dart:convert';
import 'dart:io';

import 'package:deensathi/features/khatm/domain/quran_pages.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks on the bundled Quran data (built by tool/quran/build_quran.py).
/// Byte-for-byte comparison with the sources is the script's `verify` step.
void main() {
  final index = File('assets/quran/index.json');
  final skip = index.existsSync()
      ? null
      : 'assets/quran not built (run tool/quran/build_quran.py build)';

  Map<String, dynamic> json(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

  test('114 surahs and 6,236 ayahs, every ayah in all translations', () {
    final surahs = (json(index.path)['surahs'] as List)
        .cast<Map<String, dynamic>>();
    expect(surahs, hasLength(114));
    var total = 0;
    for (final s in surahs) {
      final id = s['id'] as int;
      final file = json(
        'assets/quran/surah/${id.toString().padLeft(3, '0')}.json',
      );
      final ayahs = (file['ayahs'] as List).cast<Map<String, dynamic>>();
      expect(ayahs, hasLength(s['ayahs']), reason: 'surah $id');
      for (final a in ayahs) {
        expect((a['ar'] as String).trim(), isNotEmpty);
        expect(
          (a['tr'] as Map).keys,
          containsAll(['bengali_zakaria', 'bengali_rwwad', 'english_saheeh']),
        );
      }
      total += ayahs.length;
    }
    expect(total, 6236);
  }, skip: skip);

  test('translations carry a version for the Sources screen', () {
    final translations = (json(index.path)['translations'] as List)
        .cast<Map<String, dynamic>>();
    expect(translations.map((t) => t['key']), [
      'bengali_zakaria',
      'bengali_rwwad',
      'english_saheeh',
    ]);
    for (final t in translations) {
      expect(
        t['version'],
        matches(RegExp(r'^\d+\.\d+\.\d+$')),
        reason: '${t['key']}',
      );
    }
  }, skip: skip);

  test('Khatm planner juz pages match Tanzil metadata', () {
    final starts = (json(index.path)['juz_starts'] as List)
        .map((j) => (j as Map<String, dynamic>)['page'] as int)
        .toList();
    expect(starts, QuranPages.juzStartPages);
  }, skip: skip);
}
