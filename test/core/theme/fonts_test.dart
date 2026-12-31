import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// The characters a TrueType font can draw (its `cmap` table).
Set<int> _characters(String path) {
  final data = ByteData.sublistView(File(path).readAsBytesSync());
  final tables = data.getUint16(4);
  final cmap = [
    for (var i = 0; i < tables; i++)
      if (data.getUint32(12 + 16 * i) == 0x636d6170)
        data.getUint32(20 + 16 * i),
  ].single;
  final found = <int>{};
  for (var i = 0; i < data.getUint16(cmap + 2); i++) {
    final at = cmap + data.getUint32(cmap + 8 + 8 * i);
    switch (data.getUint16(at)) {
      case 4:
        final count = data.getUint16(at + 6) ~/ 2;
        for (var s = 0; s < count; s++) {
          final end = data.getUint16(at + 14 + 2 * s);
          final start = data.getUint16(at + 16 + 2 * (count + s));
          if (end == 0xffff) continue;
          found.addAll([for (var c = start; c <= end; c++) c]);
        }
      case 12:
        for (var g = 0; g < data.getUint32(at + 12); g++) {
          final start = data.getUint32(at + 16 + 12 * g);
          final end = data.getUint32(at + 20 + 12 * g);
          found.addAll([for (var c = start; c <= end; c++) c]);
        }
    }
  }
  return found;
}

Iterable<String> _strings(Object? json) => switch (json) {
  final String s => [s],
  final List<Object?> list => list.expand(_strings),
  final Map<String, Object?> map => map.values.expand(_strings),
  _ => const [],
};

/// Characters in these files that none of [fonts] can draw.
Set<String> _missing(Iterable<File> files, List<Set<int>> fonts) => {
  for (final file in files)
    for (final text in _strings(jsonDecode(file.readAsStringSync())))
      for (final c in text.runes)
        if (c > 0x20 && !fonts.any((f) => f.contains(c)))
          String.fromCharCode(c),
};

Iterable<File> _json(String directory) =>
    Directory(directory).listSync(recursive: true).whereType<File>();

void main() {
  final arabic = _characters('assets/fonts/Amiri-Regular.ttf');

  test('Amiri draws every character of the Quran', () {
    expect(_missing(_json('assets/quran/ar'), [arabic]), isEmpty);
  });

  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    test('Hind Siliguri $weight (Amiri for Arabic) draws the rest', () {
      final fonts = [
        _characters('assets/fonts/HindSiliguri-$weight.ttf'),
        arabic,
      ];
      expect(
        _missing([
          File('lib/core/l10n/app_bn.arb'),
          File('lib/core/l10n/app_en.arb'),
          File('assets/data/duas.json'),
          File('assets/data/districts.json'),
          File('assets/quran/index.json'),
        ], fonts),
        isEmpty,
      );
      // One footnote has a Gujarati digit in the source text; the phone's own
      // font draws it.
      expect(
        _missing([
          ..._json('assets/quran/tr'),
          ..._json('assets/quran/fn'),
        ], fonts),
        {'\u{ae7}'},
      );
    });
  }
}
