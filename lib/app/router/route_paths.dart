/// Every route path in one place. Navigate with `context.go(RoutePaths.quran)`,
/// never with a typed string.
abstract final class RoutePaths {
  static const String home = '/';
  static const String timetable = '/timetable';
  static const String khatm = '/khatm';
  static const String quran = '/quran';

  /// Reader route pattern; build links with [surah].
  static const String surahPattern = '/quran/:surah';
  static String surah(int id, {int? ayah}) =>
      ayah == null ? '/quran/$id' : '/quran/$id?ayah=$ayah';

  /// Opens the reader at the first ayah of a mushaf page (1–604).
  static const String quranPagePattern = '/quran/page/:page';
  static String quranPage(int page) => '/quran/page/$page';
  static const String tracker = '/tracker';
  static const String duas = '/duas';

  /// One dua on its own; ids are those in `assets/data/duas.json`.
  static const String duaPattern = '/duas/:id';
  static String dua(String id) => '/duas/$id';
  static const String laylatulQadrDuaId = 'laylatul-qadr';
  static const String more = '/more';
  static const String settings = '/settings';
  static const String settingsLocation = '/settings/location';
  static const String settingsPrayer = '/settings/prayer';
  static const String settingsAccount = '/settings/account';
  static const String settingsBattery = '/settings/battery';
  static const String sources = '/sources';
  static const String install = '/install';
  static const String tasbih = '/tasbih';
  static const String qibla = '/qibla';

  /// First-run flow: language → location → reminders.
  static const String welcome = '/welcome';

  static const String groups = '/groups';
  static const String groupNew = '/groups/new';
  static const String groupJoin = '/groups/join';
  static const String groupPattern = '/groups/:id';
  static String group(String id) => '/groups/$id';
  static const String groupSettingsPattern = '/groups/:id/settings';
  static String groupSettings(String id) => '/groups/$id/settings';

  /// Invite links; `AppUrls.groupInvite` builds the full address.
  static const String invitePrefix = '/join/';
  static const String invitePattern = '/join/:code';
}
