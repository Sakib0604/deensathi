import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';

/// Bundled Quran text. Loads only what a screen shows: the index once, a
/// surah's Arabic + one translation when opened, footnotes on request.
abstract interface class QuranRepository {
  Future<Result<QuranIndex>> index();

  Future<Result<SurahText>> surah(int id, {String? translationKey});

  /// Footnotes per ayah (empty string = none) for one surah and translation.
  Future<Result<List<String>>> footnotes(int id, String translationKey);
}

abstract interface class QuranPrefsRepository {
  Result<QuranPrefs> read();

  Future<Result<void>> save(QuranPrefs prefs);
}
