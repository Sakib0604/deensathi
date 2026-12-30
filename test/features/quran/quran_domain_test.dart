import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/presentation/widgets/ayah_card.dart';
import 'package:deensathi/features/quran/presentation/widgets/footnote_text.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  group('AyahRef', () {
    test('parses and orders positions', () {
      expect(AyahRef.tryParse('2:255'), const AyahRef(2, 255));
      expect(AyahRef.tryParse('115:1'), isNull);
      expect(AyahRef.tryParse('x'), isNull);
      expect(
        ([const AyahRef(3, 1), const AyahRef(2, 286)]..sort()).first,
        const AyahRef(2, 286),
      );
    });
  });

  group('QuranPrefs', () {
    test('bookmarks toggle and stay sorted', () {
      var prefs = const QuranPrefs();
      prefs = prefs.toggleBookmark(const AyahRef(18, 10));
      prefs = prefs.toggleBookmark(const AyahRef(2, 255));
      expect(prefs.bookmarks, [const AyahRef(2, 255), const AyahRef(18, 10)]);
      prefs = prefs.toggleBookmark(const AyahRef(2, 255));
      expect(prefs.bookmarks, [const AyahRef(18, 10)]);
    });

    test('text size stays within limits', () {
      expect(
        const QuranPrefs().copyWith(textScale: 9).textScale,
        QuranPrefs.maxTextScale,
      );
      expect(
        const QuranPrefs().copyWith(textScale: 0).textScale,
        QuranPrefs.minTextScale,
      );
    });

    test('translation defaults to the app language, choice wins', () {
      const keys = ['bengali_zakaria', 'bengali_rwwad', 'english_saheeh'];
      const lang = {
        'bengali_zakaria': 'bn',
        'bengali_rwwad': 'bn',
        'english_saheeh': 'en',
      };
      expect(
        const QuranPrefs().translationFor('bn', keys, lang),
        'bengali_zakaria',
      );
      expect(
        const QuranPrefs().translationFor('en', keys, lang),
        'english_saheeh',
      );
      expect(
        const QuranPrefs(
          translationKey: 'bengali_rwwad',
        ).translationFor('en', keys, lang),
        'bengali_rwwad',
      );
      expect(
        const QuranPrefs(
          translationKey: 'gone',
        ).translationFor('bn', keys, lang),
        'bengali_zakaria',
      );
    });
  });

  test('surah search by number and names', () {
    const s = SurahInfo(
      id: 18,
      ayahCount: 110,
      nameAr: 'الكهف',
      nameBn: 'আল-কাহফ',
      nameTranslit: 'Al-Kahf',
      nameEn: 'The Cave',
      isMeccan: true,
      startPage: 293,
    );
    expect(s.matches('18'), isTrue);
    expect(s.matches('কাহফ'), isTrue);
    expect(s.matches('cave'), isTrue);
    expect(s.matches('kahf'), isTrue);
    expect(s.matches('19'), isFalse);
  });

  test('footnote markup: only <b> becomes bold, text is unchanged', () {
    const src = '<b> নাম: </b> সূরা আল-ফাতিহা <b>১</b> শেষ';
    final runs = FootnoteText.runs(src);
    expect(runs, [
      (' নাম: ', true),
      (' সূরা আল-ফাতিহা ', false),
      ('১', true),
      (' শেষ', false),
    ]);
    expect(
      runs.map((r) => r.$1).join(),
      src.replaceAll('<b>', '').replaceAll('</b>', ''),
    );
  });

  test('footnote markers are detected in both scripts', () {
    expect(AyahCard.hasFootnoteMarker('আল্লাহ্‌র নামে [২]'), isTrue);
    expect(AyahCard.hasFootnoteMarker('of Allāh[8] -'), isTrue);
    expect(AyahCard.hasFootnoteMarker('those [who] believe'), isFalse);
    expect(AyahCard.hasFootnoteMarker(null), isFalse);
  });

  group('AssetQuranRepository (bundled data)', () {
    final repo = diskQuranRepository();

    test('index has 114 surahs, 30 juz, 3 translations', () async {
      final index = (await repo.index()).getOrThrow();
      expect(index.surahs, hasLength(114));
      expect(index.juzStarts, hasLength(30));
      expect(index.surah(2).nameBn, 'আল-বাকারা');
      expect(index.translations.map((t) => t.language), ['bn', 'bn', 'en']);
    });

    test('a surah loads Arabic plus only the requested translation', () async {
      final surah = (await repo.surah(
        2,
        translationKey: 'bengali_rwwad',
      )).getOrThrow();
      expect(surah.ayahs, hasLength(286));
      expect(surah.translation?.key, 'bengali_rwwad');
      expect(surah.ayahs[254].translation, isNotEmpty);
      expect(surah.bismillah, isNotNull);
      final plain = (await repo.surah(1)).getOrThrow();
      expect(plain.ayahs.first.translation, isNull);
      expect(plain.bismillah, isNull, reason: 'Al-Fatiha: bismillah is ayah 1');
    });

    test('footnotes load separately and line up with ayahs', () async {
      final notes = (await repo.footnotes(2, 'english_saheeh')).getOrThrow();
      expect(notes, hasLength(286));
      expect(notes[1], startsWith('[8]'));
    });

    test('unknown surah is an error, not a crash', () async {
      expect(await repo.surah(115), isA<Err<SurahText>>());
    });
  });
}
