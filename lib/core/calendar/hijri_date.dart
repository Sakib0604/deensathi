/// Hijri (Islamic) date from the arithmetic "tabular" calendar, shifted by a
/// whole-day offset to match a country's moon sighting.
///
/// The tabular calendar can differ from the sighted one by a day or two, so
/// the offset is data (Remote Config `hijri_offset_<country>`), never fixed in
/// code. Bangladesh 1447: offset −1 matches 1 Ramadan (19 Feb 2026) and Eid
/// (21 Mar 2026).
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;

  /// 1 = Muharram … 9 = Ramadan … 12 = Dhu al-Hijjah.
  final int month;
  final int day;

  static const int ramadan = 9;

  /// Julian day number of 1 Muharram 1 AH (civil epoch, 16 July 622).
  static const int _epoch = 1948440;

  /// The Hijri date of the civil day [date] (time of day is ignored).
  factory HijriDate.fromGregorian(DateTime date, {int dayOffset = 0}) {
    final jd = _julianDay(date) + dayOffset;
    final year = ((30 * (jd - _epoch) + 10646) / 10631).floor();
    var month = 12;
    while (month > 1 && jd < _toJulianDay(year, month, 1)) {
      month--;
    }
    return HijriDate(year, month, jd - _toJulianDay(year, month, 1) + 1);
  }

  /// The civil date on which this Hijri date falls, using the same offset.
  DateTime toGregorian({int dayOffset = 0}) =>
      _fromJulianDay(_toJulianDay(year, month, day) - dayOffset);

  bool get isRamadan => month == ramadan;

  static int _toJulianDay(int year, int month, int day) =>
      day +
      (29.5 * (month - 1)).ceil() +
      (year - 1) * 354 +
      ((3 + 11 * year) / 30).floor() +
      _epoch -
      1;

  static int _julianDay(DateTime date) =>
      DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(2000, 1, 1)).inDays +
      2451545;

  static DateTime _fromJulianDay(int jd) {
    final utc = DateTime.utc(2000, 1, 1).add(Duration(days: jd - 2451545));
    return DateTime(utc.year, utc.month, utc.day);
  }

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$day/$month/$year AH';
}
