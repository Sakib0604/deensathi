import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsQuranPrefsRepository implements QuranPrefsRepository {
  const PrefsQuranPrefsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _lastRead = 'quran.lastRead';
  static const String _bookmarks = 'quran.bookmarks';
  static const String _translation = 'quran.translation';
  static const String _showTranslation = 'quran.showTranslation';
  static const String _textScale = 'quran.textScale';
  static const Set<String> keys = {
    _lastRead,
    _bookmarks,
    _translation,
    _showTranslation,
    _textScale,
  };

  @override
  Result<QuranPrefs> read() {
    try {
      final bookmarks =
          (_prefs.getStringList(_bookmarks) ?? const [])
              .map(AyahRef.tryParse)
              .whereType<AyahRef>()
              .toSet()
              .toList()
            ..sort();
      return Ok(
        QuranPrefs(
          lastRead: AyahRef.tryParse(_prefs.getString(_lastRead)),
          bookmarks: bookmarks,
          translationKey: _prefs.getString(_translation),
          showTranslation: _prefs.getBool(_showTranslation) ?? true,
          textScale: (_prefs.getDouble(_textScale) ?? 1.0).clamp(
            QuranPrefs.minTextScale,
            QuranPrefs.maxTextScale,
          ),
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Quran prefs: $e'));
    }
  }

  @override
  Future<Result<void>> save(QuranPrefs prefs) async {
    try {
      final lastRead = prefs.lastRead;
      if (lastRead == null) {
        await _prefs.remove(_lastRead);
      } else {
        await _prefs.setString(_lastRead, '$lastRead');
      }
      await _prefs.setStringList(_bookmarks, [
        for (final b in prefs.bookmarks) '$b',
      ]);
      final translation = prefs.translationKey;
      if (translation == null) {
        await _prefs.remove(_translation);
      } else {
        await _prefs.setString(_translation, translation);
      }
      await _prefs.setBool(_showTranslation, prefs.showTranslation);
      await _prefs.setDouble(_textScale, prefs.textScale);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Quran prefs: $e'));
    }
  }
}
