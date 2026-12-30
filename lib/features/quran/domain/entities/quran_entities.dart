/// Quran data as the app uses it. Text fields hold the source text exactly
/// as published (Tanzil / QuranEnc) and must never be altered.
library;

class SurahInfo {
  const SurahInfo({
    required this.id,
    required this.ayahCount,
    required this.nameAr,
    required this.nameBn,
    required this.nameTranslit,
    required this.nameEn,
    required this.isMeccan,
    required this.startPage,
  });

  final int id;
  final int ayahCount;
  final String nameAr;
  final String nameBn;
  final String nameTranslit;
  final String nameEn;
  final bool isMeccan;
  final int startPage;

  String name({required bool bangla}) => bangla ? nameBn : nameTranslit;

  /// Search by number or any of the names, ignoring case.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (int.tryParse(q) == id) return true;
    return nameBn.contains(q) ||
        nameAr.contains(q) ||
        nameTranslit.toLowerCase().contains(q) ||
        nameEn.toLowerCase().contains(q);
  }
}

class JuzStart {
  const JuzStart({
    required this.juz,
    required this.surah,
    required this.ayah,
    required this.page,
  });

  final int juz;
  final int surah;
  final int ayah;
  final int page;
}

class TranslationInfo {
  const TranslationInfo({
    required this.key,
    required this.language,
    required this.name,
    required this.publisher,
    required this.version,
  });

  final String key;

  /// `bn` or `en`.
  final String language;
  final String name;
  final String publisher;
  final String version;
}

class QuranIndex {
  const QuranIndex({
    required this.surahs,
    required this.juzStarts,
    required this.translations,
  });

  final List<SurahInfo> surahs;
  final List<JuzStart> juzStarts;
  final List<TranslationInfo> translations;

  SurahInfo surah(int id) => surahs[id - 1];

  /// The surah being read when [page] begins: the last one that started on
  /// an earlier page. It may end exactly at the page break, in which case
  /// the page opens with the next surah.
  SurahInfo surahBeforePage(int page) =>
      surahs.lastWhere((s) => s.startPage < page, orElse: () => surahs.first);

  TranslationInfo? translation(String key) {
    for (final t in translations) {
      if (t.key == key) return t;
    }
    return null;
  }
}

class Ayah {
  const Ayah({
    required this.number,
    required this.arabic,
    required this.juz,
    required this.page,
    required this.isSajda,
    this.translation,
  });

  final int number;
  final String arabic;
  final int juz;
  final int page;
  final bool isSajda;
  final String? translation;
}

class SurahText {
  const SurahText({
    required this.info,
    required this.ayahs,
    this.bismillah,
    this.translation,
  });

  final SurahInfo info;

  /// Shown above the first ayah (null for Al-Fatiha, where it is ayah 1,
  /// and for At-Tawbah).
  final String? bismillah;
  final List<Ayah> ayahs;
  final TranslationInfo? translation;
}

/// A position in the Quran: surah and ayah.
class AyahRef implements Comparable<AyahRef> {
  const AyahRef(this.surah, this.ayah);

  /// `"2:255"`, as stored.
  static AyahRef? tryParse(String? raw) {
    final parts = raw?.split(':');
    if (parts == null || parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null || s < 1 || s > 114 || a < 1) return null;
    return AyahRef(s, a);
  }

  final int surah;
  final int ayah;

  @override
  String toString() => '$surah:$ayah';

  @override
  int compareTo(AyahRef other) =>
      surah != other.surah ? surah - other.surah : ayah - other.ayah;

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}
