import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BanglaDigits', () {
    test('converts every Western digit', () {
      expect(BanglaDigits.convert('0123456789'), '০১২৩৪৫৬৭৮৯');
    });

    test('keeps other characters', () {
      expect(BanglaDigits.convert('5:08 PM'), '৫:০৮ PM');
    });
  });

  group('TimeFormat', () {
    test('clock uses 12-hour time', () {
      expect(
        TimeFormat.clock(DateTime(2027, 2, 8, 17, 49), bangla: false),
        '5:49',
      );
      expect(
        TimeFormat.clock(DateTime(2027, 2, 8, 12, 5), bangla: true),
        '১২:০৫',
      );
    });

    test('countdown never goes negative', () {
      expect(
        TimeFormat.countdown(const Duration(seconds: -5), bangla: false),
        '00:00:00',
      );
      expect(
        TimeFormat.countdown(
          const Duration(hours: 2, minutes: 14, seconds: 36),
          bangla: true,
        ),
        '০২:১৪:৩৬',
      );
    });
  });
}
