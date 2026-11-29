import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';

/// The reader's choices and place. Stays on the device.
class QuranPrefs {
  const QuranPrefs({
    this.lastRead,
    this.bookmarks = const [],
    this.translationKey,
    this.showTranslation = true,
    this.textScale = 1.0,
  });

  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.6;
  static const double textScaleStep = 0.15;

  final AyahRef? lastRead;

  /// Sorted by position in the Quran.
  final List<AyahRef> bookmarks;

  /// Null = the default for the app language.
  final String? translationKey;
  final bool showTranslation;
  final double textScale;

  bool isBookmarked(AyahRef ref) => bookmarks.contains(ref);

  /// The translation to show: the user's choice, else the first one in the
  /// app language (Bangla → Zakaria, English → Saheeh).
  String translationFor(
    String languageCode,
    List<String> keysInOrder,
    Map<String, String> languageOfKey,
  ) {
    final chosen = translationKey;
    if (chosen != null && languageOfKey.containsKey(chosen)) return chosen;
    return keysInOrder.firstWhere(
      (k) => languageOfKey[k] == languageCode,
      orElse: () => keysInOrder.first,
    );
  }

  QuranPrefs copyWith({
    AyahRef? lastRead,
    List<AyahRef>? bookmarks,
    String? translationKey,
    bool? showTranslation,
    double? textScale,
  }) => QuranPrefs(
    lastRead: lastRead ?? this.lastRead,
    bookmarks: bookmarks ?? this.bookmarks,
    translationKey: translationKey ?? this.translationKey,
    showTranslation: showTranslation ?? this.showTranslation,
    textScale: (textScale ?? this.textScale).clamp(minTextScale, maxTextScale),
  );

  QuranPrefs toggleBookmark(AyahRef ref) {
    final next = {...bookmarks};
    if (!next.remove(ref)) next.add(ref);
    return copyWith(bookmarks: next.toList()..sort());
  }
}
