/// Calendar dates as `yyyy-mm-dd` keys for stored logs.
abstract final class DateKey {
  static String of(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// The local date (midnight) of [key], or null if it isn't a date.
  static DateTime? parse(String key) {
    final date = DateTime.tryParse(key);
    return date == null ? null : DateTime(date.year, date.month, date.day);
  }
}
