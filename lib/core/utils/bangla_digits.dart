/// Converts Western digits to Bangla digits: `5:08` → `৫:০৮`.
abstract final class BanglaDigits {
  static const List<String> _digits = [
    '০',
    '১',
    '২',
    '৩',
    '৪',
    '৫',
    '৬',
    '৭',
    '৮',
    '৯',
  ];
  static final RegExp _western = RegExp('[0-9]');

  static String convert(String input) {
    return input.replaceAllMapped(_western, (m) => _digits[int.parse(m[0]!)]);
  }
}

extension LocalizedDigits on String {
  /// Bangla digits when [bangla] is true, unchanged otherwise.
  String withDigits({required bool bangla}) =>
      bangla ? BanglaDigits.convert(this) : this;
}
