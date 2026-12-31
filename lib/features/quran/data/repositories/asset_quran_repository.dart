import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';

/// Reads the split JSON under `assets/quran/` (see tool/quran/build_quran.py).
/// [loadString] is injected so tests read files from disk.
class AssetQuranRepository implements QuranRepository {
  AssetQuranRepository({
    required this.loadString,
    this.unreadable = FailureType.unknown,
  });

  static const String root = 'assets/quran';

  /// Pages in the Madani mushaf.
  static const int pageCount = 604;

  final Future<String> Function(String path) loadString;

  /// What a file that can't be read means here.
  final FailureType unreadable;
  QuranIndex? _index;

  static String _file(int id) => '${id.toString().padLeft(3, '0')}.json';

  @override
  Future<Result<QuranIndex>> index() async {
    final cached = _index;
    if (cached != null) return Ok(cached);
    try {
      final json =
          jsonDecode(await loadString('$root/index.json'))
              as Map<String, dynamic>;
      final index = QuranIndex(
        surahs: [
          for (final s in (json['surahs'] as List).cast<Map<String, dynamic>>())
            SurahInfo(
              id: s['id'] as int,
              ayahCount: s['ayahs'] as int,
              nameAr: s['name_ar'] as String,
              nameBn: s['name_bn'] as String,
              nameTranslit: s['name_translit'] as String,
              nameEn: s['name_en'] as String,
              isMeccan: s['revelation'] == 'Meccan',
              startPage: s['page'] as int,
            ),
        ],
        juzStarts: [
          for (final (i, j)
              in (json['juz_starts'] as List)
                  .cast<Map<String, dynamic>>()
                  .indexed)
            JuzStart(
              juz: i + 1,
              surah: j['surah'] as int,
              ayah: j['ayah'] as int,
              page: j['page'] as int,
            ),
        ],
        translations: [
          for (final t
              in (json['translations'] as List).cast<Map<String, dynamic>>())
            TranslationInfo(
              key: t['key'] as String,
              language: t['language'] as String,
              name: t['name'] as String,
              publisher: t['publisher'] as String,
              version: t['version'] as String,
            ),
        ],
      );
      _index = index;
      return Ok(index);
    } on Object catch (e) {
      return Err(AppFailure(unreadable, message: 'Quran index: $e'));
    }
  }

  @override
  Future<Result<SurahText>> surah(int id, {String? translationKey}) async {
    final QuranIndex quran;
    switch (await index()) {
      case Ok(:final value):
        quran = value;
      case Err(:final failure):
        return Err(failure);
    }
    if (id < 1 || id > quran.surahs.length) {
      return const Err(AppFailure(FailureType.notFound));
    }
    try {
      final arabic =
          jsonDecode(await loadString('$root/ar/${_file(id)}'))
              as Map<String, dynamic>;
      final translation = translationKey == null
          ? null
          : quran.translation(translationKey);
      final texts = translation == null
          ? null
          : (jsonDecode(
                      await loadString(
                        '$root/tr/${translation.key}/${_file(id)}',
                      ),
                    )
                    as List)
                .cast<String>();
      final rows = (arabic['ayahs'] as List).cast<List<dynamic>>();
      return Ok(
        SurahText(
          info: quran.surah(id),
          bismillah: arabic['bismillah'] as String?,
          translation: translation,
          ayahs: [
            for (final (i, row) in rows.indexed)
              Ayah(
                number: i + 1,
                arabic: row[0] as String,
                juz: row[1] as int,
                page: row[2] as int,
                isSajda: row[3] == 1,
                translation: texts?[i],
              ),
          ],
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(unreadable, message: 'Surah $id: $e'));
    }
  }

  @override
  Future<Result<AyahRef>> pageStart(int page) async {
    final QuranIndex quran;
    switch (await index()) {
      case Ok(:final value):
        quran = value;
      case Err(:final failure):
        return Err(failure);
    }
    final target = page.clamp(1, pageCount);
    final before = quran.surahBeforePage(target);
    return (await surah(before.id)).fold(
      onOk: (text) {
        for (final ayah in text.ayahs) {
          if (ayah.page >= target) return Ok(AyahRef(before.id, ayah.number));
        }
        return Ok(AyahRef(before.id + 1, 1));
      },
      onErr: Err.new,
    );
  }

  @override
  Future<Result<List<String>>> footnotes(int id, String translationKey) async {
    try {
      final notes = jsonDecode(
        await loadString('$root/fn/$translationKey/${_file(id)}'),
      );
      return Ok((notes as List).cast<String>());
    } on Object catch (e) {
      return Err(AppFailure(unreadable, message: 'Footnotes $id: $e'));
    }
  }
}
