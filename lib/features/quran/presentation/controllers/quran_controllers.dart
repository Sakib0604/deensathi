import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/quran/data/quran_providers.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Surahs, juz starts and translations (one small file, loaded once).
final quranIndexProvider = FutureProvider<QuranIndex>(
  (ref) async =>
      (await ref.watch(quranRepositoryProvider).index()).getOrThrow(),
  // Here and below: show the error and its button instead of trying again
  // behind an endless spinner.
  retry: (_, _) => null,
);

/// Last read, bookmarks, translation choice and text size.
class QuranPrefsNotifier extends Notifier<QuranPrefs> {
  @override
  QuranPrefs build() => ref
      .watch(quranPrefsRepositoryProvider)
      .read()
      .fold(onOk: (p) => p, onErr: (_) => const QuranPrefs());

  Future<void> setLastRead(AyahRef ref) => ref == state.lastRead
      ? Future.value()
      : _save(state.copyWith(lastRead: ref));

  Future<void> toggleBookmark(AyahRef ref) => _save(state.toggleBookmark(ref));

  Future<void> setTranslation(String key) =>
      _save(state.copyWith(translationKey: key));

  Future<void> toggleTranslation() =>
      _save(state.copyWith(showTranslation: !state.showTranslation));

  Future<void> changeTextScale(int steps) => _save(
    state.copyWith(
      textScale: state.textScale + steps * QuranPrefs.textScaleStep,
    ),
  );

  Future<void> _save(QuranPrefs next) async {
    state = next;
    await ref.read(quranPrefsRepositoryProvider).save(next);
  }
}

final quranPrefsProvider = NotifierProvider<QuranPrefsNotifier, QuranPrefs>(
  QuranPrefsNotifier.new,
);

/// The translation shown: the user's choice, else the app language's first.
final activeTranslationProvider = FutureProvider<TranslationInfo>((ref) async {
  final index = await ref.watch(quranIndexProvider.future);
  final language = ref.watch(appSettingsProvider.select((s) => s.languageCode));
  final chosen = ref.watch(quranPrefsProvider.select((p) => p.translationKey));
  final key = QuranPrefs(translationKey: chosen).translationFor(
    language,
    [for (final t in index.translations) t.key],
    {for (final t in index.translations) t.key: t.language},
  );
  return index.translation(key)!;
}, retry: (_, _) => null);

/// One surah with the active translation. Freed when the reader closes.
final surahTextProvider = FutureProvider.autoDispose.family<SurahText, int>((
  ref,
  id,
) async {
  final translation = await ref.watch(activeTranslationProvider.future);
  final result = await ref
      .watch(quranRepositoryProvider)
      .surah(id, translationKey: translation.key);
  return result.getOrThrow();
}, retry: (_, _) => null);

/// Where a mushaf page begins; Al-Fatiha if the data can't be read, so a
/// link always opens the reader (which shows its own error).
final quranPageStartProvider = FutureProvider.autoDispose.family<AyahRef, int>(
  (ref, page) async =>
      (await ref.watch(quranRepositoryProvider).pageStart(page)).fold(
        onOk: (start) => start,
        onErr: (_) => const AyahRef(1, 1),
      ),
);

/// Footnotes of one surah in one translation, loaded only when asked for.
final footnotesProvider = FutureProvider.autoDispose
    .family<List<String>, ({int surah, String key})>((ref, args) async {
      final result = await ref
          .watch(quranRepositoryProvider)
          .footnotes(args.surah, args.key);
      return result.getOrThrow();
    }, retry: (_, _) => null);

enum QuranListTab { surah, para, bookmarks }

class QuranListState {
  const QuranListState({this.tab = QuranListTab.surah, this.query = ''});

  final QuranListTab tab;
  final String query;
}

class QuranListController extends Notifier<QuranListState> {
  @override
  QuranListState build() => const QuranListState();

  void selectTab(QuranListTab tab) =>
      state = QuranListState(tab: tab, query: state.query);

  void search(String query) =>
      state = QuranListState(tab: state.tab, query: query);
}

final quranListControllerProvider =
    NotifierProvider<QuranListController, QuranListState>(
      QuranListController.new,
    );

/// Surahs matching the search.
final filteredSurahsProvider = Provider<AsyncValue<List<SurahInfo>>>((ref) {
  final query = ref.watch(quranListControllerProvider.select((s) => s.query));
  return ref
      .watch(quranIndexProvider)
      .whenData(
        (index) => index.surahs.where((s) => s.matches(query)).toList(),
      );
});
