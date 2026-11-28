/// Every route path in one place. Navigate with `context.go(RoutePaths.quran)`,
/// never with a typed string.
abstract final class RoutePaths {
  static const String home = '/';
  static const String quran = '/quran';
  static const String tracker = '/tracker';
  static const String duas = '/duas';
  static const String more = '/more';

  // Added in later weeks:
  // static String join(String code) => '/join/$code';
}
