import 'package:deensathi/core/utils/bangla_digits.dart';

/// Pure formatting helpers (no Flutter imports), so they are easy to test.
abstract final class TimeFormat {
  /// 17:49 → `5:49` (12-hour, no AM/PM; the screen shows the period by name).
  static String clock(DateTime time, {required bool bangla}) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute'.withDigits(bangla: bangla);
  }

  /// 2h 14m 36s → `02:14:36`.
  static String countdown(Duration remaining, {required bool bangla}) {
    final d = remaining.isNegative ? Duration.zero : remaining;
    String two(int n) => n.toString().padLeft(2, '0');
    final text =
        '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return text.withDigits(bangla: bangla);
  }
}
