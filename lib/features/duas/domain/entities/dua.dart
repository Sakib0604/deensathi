/// Tabs on the Duas screen, in display order. [id] is the value in
/// `assets/data/duas.json`.
enum DuaCategory {
  ramadan('ramadan'),
  morningEvening('morningEvening'),
  prayer('prayer'),
  daily('daily');

  const DuaCategory(this.id);

  final String id;

  static DuaCategory? fromId(String id) {
    for (final c in values) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// Text in both app languages.
class LocalText {
  const LocalText({required this.bn, required this.en});

  final String bn;
  final String en;

  String of({required bool bangla}) => bangla ? bn : en;
}

/// One dua: Arabic, pronunciation, meaning and source (all required, see
/// CLAUDE.md section 5). The Arabic is shown exactly as stored.
class Dua {
  const Dua({
    required this.id,
    required this.category,
    required this.title,
    required this.arabic,
    required this.pronunciation,
    required this.meaning,
    required this.source,
    this.when,
  });

  final String id;
  final DuaCategory category;
  final LocalText title;

  /// When to say it ("ইফতারের পর"), shown as a badge.
  final LocalText? when;
  final String arabic;
  final LocalText pronunciation;
  final LocalText meaning;
  final LocalText source;
}
