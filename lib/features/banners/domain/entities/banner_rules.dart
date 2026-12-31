import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/platform/install/install_platform.dart';

/// What the user closed, kept on the device.
class BannerDismissals {
  const BannerDismissals({this.announcementKey, this.getAppDismissedOn});

  /// [BannerRules.keyOf] of the announcement last closed.
  final String? announcementKey;

  /// The day the "Get the Android app" banner was last closed.
  final DateTime? getAppDismissedOn;
}

/// When the Home banners show. Plain Dart, unit tested.
abstract final class BannerRules {
  /// A closed "Get the Android app" banner comes back after this long.
  static const int getAppSnoozeDays = 14;

  /// Shown unless this exact announcement was closed; a new text shows
  /// again even if the previous one was closed.
  static bool showAnnouncement(Announcement? a, BannerDismissals d) =>
      a != null && d.announcementKey != keyOf(a);

  /// Only in an Android phone's browser, while the switch is on (reminders
  /// and the widget need the app), and not within [getAppSnoozeDays] of
  /// being closed.
  static bool showGetApp({
    required bool switchedOn,
    required InstallPlatform platform,
    required BannerDismissals dismissals,
    required DateTime today,
  }) {
    if (!switchedOn || platform != InstallPlatform.androidBrowser) {
      return false;
    }
    final closed = dismissals.getAppDismissedOn;
    if (closed == null) return true;
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(closed.year, closed.month, closed.day)).inDays;
    return days >= getAppSnoozeDays;
  }

  /// A short, stable fingerprint of an announcement's text (FNV-1a, 32-bit),
  /// so the device stores this instead of the whole message.
  static String keyOf(Announcement a) {
    var hash = 0x811c9dc5;
    for (final unit in '${a.bn}\u0000${a.en}'.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
