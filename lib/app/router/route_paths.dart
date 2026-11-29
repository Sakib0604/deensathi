/// Every route path in one place. Navigate with `context.go(RoutePaths.quran)`,
/// never with a typed string.
abstract final class RoutePaths {
  static const String home = '/';
  static const String timetable = '/timetable';
  static const String khatm = '/khatm';
  static const String quran = '/quran';
  static const String tracker = '/tracker';
  static const String duas = '/duas';
  static const String more = '/more';

  /// First-run flow: language → location → reminders.
  static const String welcome = '/welcome';

  // Added in later weeks:
  // static String join(String code) => '/join/$code';
}
