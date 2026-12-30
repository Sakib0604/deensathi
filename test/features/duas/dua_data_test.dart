import 'dart:convert';
import 'dart:io';

import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/duas/data/repositories/asset_dua_repository.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:deensathi/features/duas/presentation/controllers/duas_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<Dua>> loadDuas() async => (await AssetDuaRepository(
  loadJson: () => File(AssetDuaRepository.assetPath).readAsString(),
).allDuas()).getOrThrow();

void main() {
  test('every dua has all parts, in both languages', () async {
    final duas = await loadDuas();
    expect(duas, isNotEmpty);
    expect(duas.map((d) => d.id).toSet(), hasLength(duas.length));
    final arabicOnly = RegExp(r'^[؀-ۿ\s،]+$');
    for (final d in duas) {
      expect(arabicOnly.hasMatch(d.arabic), isTrue, reason: d.id);
      for (final t in [d.title, d.pronunciation, d.meaning, d.source]) {
        expect(t.bn.trim(), isNotEmpty, reason: d.id);
        expect(t.en.trim(), isNotEmpty, reason: d.id);
      }
    }
  });

  test('every section has duas; Ramadan opens on the iftar dua', () async {
    final duas = await loadDuas();
    for (final c in DuaCategory.values) {
      expect(duas.where((d) => d.category == c), isNotEmpty, reason: c.id);
    }
    final ramadan = const DuasSelection().arrange(duas);
    expect(ramadan.open!.id, 'iftar');
    expect(ramadan.open!.source.en, 'Sunan Abu Dawud 2357');
    final qadr = duas.firstWhere((d) => d.id == 'laylatul-qadr');
    expect(qadr.source.en, 'Jami at-Tirmidhi 3513');
  });

  test('the file says whether it has been reviewed', () async {
    final doc =
        jsonDecode(await File(AssetDuaRepository.assetPath).readAsString())
            as Map<String, dynamic>;
    expect(doc['reviewed'], isA<bool>());
  });

  test('arrange puts the open dua first and lists the rest', () async {
    final duas = await loadDuas();
    final view = const DuasSelection(
      category: DuaCategory.ramadan,
      duaId: 'new-moon',
    ).arrange(duas);
    expect(view.open!.id, 'new-moon');
    expect(view.others.map((d) => d.id), isNot(contains('new-moon')));
    expect(view.others.map((d) => d.id), contains('iftar'));
    expect(view.others.every((d) => d.category == DuaCategory.ramadan), isTrue);
  });

  test('bad data is an error, not a crash', () async {
    final repo = AssetDuaRepository(
      loadJson: () async => '{"duas":[{"id":"x","category":"nope"}]}',
    );
    expect(await repo.allDuas(), isA<Err<List<Dua>>>());
  });
}
