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
  static const String tracker = '/tracker';
  static const String duas = '/duas';
  static const String more = '/more';
  static const String settings = '/settings';
  static const String settingsLocation = '/settings/location';
  static const String settingsPrayer = '/settings/prayer';
  static const String settingsBattery = '/settings/battery';
  static const String sources = '/sources';
  static const String tasbih = '/tasbih';
  static const String qibla = '/qibla';

  /// First-run flow: language → location → reminders.
  static const String welcome = '/welcome';

  // Added in later weeks:
  // static String join(String code) => '/join/$code';
}
