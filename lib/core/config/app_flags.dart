import 'dart:convert';

/// Remote Config parameter names. Kept together so the console template
/// (`firebase/remoteconfig.template.json`) and the app can't drift apart.
abstract final class FlagKeys {
  // Ramadan tools (on by default; switchable per platform).
  static const khatmPlanner = 'feature_khatm_planner';
  static const tracker = 'feature_tracker';
  static const duas = 'feature_duas';
  static const tasbih = 'feature_tasbih';
  static const qibla = 'feature_qibla';
  static const last10Nights = 'feature_last10_nights';
  static const widget = 'feature_widget';

  // Online features (off by default; v1 ships with them off).
  static const groupKhatm = 'feature_group_khatm';
  static const trackerSync = 'feature_tracker_sync';
  static const googleSignIn = 'feature_google_sign_in';
  static const reportButton = 'feature_report_button';

  // Banners and emergency.
  static const getAndroidAppBanner = 'banner_get_android_app';
  static const announcementBanner = 'announcement_banner';
  static const emergencyOnlineOff = 'emergency_online_off';

  // Calendar and prayer-time calibration (Bangladesh).
  static const hijriOffsetBd = 'hijri_offset_bd';
  static const ramadanStartBd = 'ramadan_start_bd';
  static const districtOffsets = 'district_offsets';
}

/// A message shown at the top of Home, in both languages.
class Announcement {
  const Announcement({required this.bn, required this.en, this.until});

  final String bn;
  final String en;

  /// The last day it is shown; null until it is taken away.
  final DateTime? until;

  /// Tells one message from the next, to remember which one was closed.
  String get id => '$bn\n$en';

  bool isShownOn(DateTime today) => until == null || !today.isAfter(until!);
}

/// Every switch and remote value the app uses, already validated. Built from
/// raw Remote Config strings; anything missing or malformed falls back to the
/// safe built-in default, so a bad publish can never break the app.
///
/// Core features (prayer times, countdown, reminders, Quran reader) are not
/// here on purpose: they can't be switched off.
class AppFlags {
  const AppFlags({
    this.khatmPlanner = true,
    this.tracker = true,
    this.duas = true,
    this.tasbih = true,
    this.qibla = true,
    this.last10Nights = true,
    this.widget = true,
    bool groupKhatm = false,
    bool trackerSync = false,
    bool googleSignIn = false,
    bool reportButton = false,
    this.getAndroidAppBanner = true,
    this.announcement,
    this.emergencyOnlineOff = false,
    this.hijriOffsetBd = defaultHijriOffsetBd,
    this.ramadanStartBd,
    this.districtOffsets = const {},
  }) : _groupKhatm = groupKhatm,
       _trackerSync = trackerSync,
       _googleSignIn = googleSignIn,
       _reportButton = reportButton;

  /// Built from raw values (missing keys use the defaults).
  factory AppFlags.fromValues(Map<String, String> raw) {
    bool flag(String key, bool fallback) => switch (raw[key]?.trim()) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    const d = AppFlags();
    return AppFlags(
      khatmPlanner: flag(FlagKeys.khatmPlanner, d.khatmPlanner),
      tracker: flag(FlagKeys.tracker, d.tracker),
      duas: flag(FlagKeys.duas, d.duas),
      tasbih: flag(FlagKeys.tasbih, d.tasbih),
      qibla: flag(FlagKeys.qibla, d.qibla),
      last10Nights: flag(FlagKeys.last10Nights, d.last10Nights),
      widget: flag(FlagKeys.widget, d.widget),
      groupKhatm: flag(FlagKeys.groupKhatm, false),
      trackerSync: flag(FlagKeys.trackerSync, false),
      googleSignIn: flag(FlagKeys.googleSignIn, false),
      reportButton: flag(FlagKeys.reportButton, false),
      getAndroidAppBanner: flag(
        FlagKeys.getAndroidAppBanner,
        d.getAndroidAppBanner,
      ),
      announcement: _announcement(raw[FlagKeys.announcementBanner]),
      emergencyOnlineOff: flag(FlagKeys.emergencyOnlineOff, false),
      hijriOffsetBd: _hijriOffset(raw[FlagKeys.hijriOffsetBd]),
      ramadanStartBd: _date(raw[FlagKeys.ramadanStartBd]),
      districtOffsets: _districtOffsets(raw[FlagKeys.districtOffsets]),
    );
  }

  /// The values the app ships with, in Remote Config's string form. Also
  /// passed to `setDefaults` so a fresh install works offline.
  static Map<String, String> get defaultValues => const {
    FlagKeys.khatmPlanner: 'true',
    FlagKeys.tracker: 'true',
    FlagKeys.duas: 'true',
    FlagKeys.tasbih: 'true',
    FlagKeys.qibla: 'true',
    FlagKeys.last10Nights: 'true',
    FlagKeys.widget: 'true',
    FlagKeys.groupKhatm: 'false',
    FlagKeys.trackerSync: 'false',
    FlagKeys.googleSignIn: 'false',
    FlagKeys.reportButton: 'false',
    FlagKeys.getAndroidAppBanner: 'true',
    FlagKeys.announcementBanner: '{}',
    FlagKeys.emergencyOnlineOff: 'false',
    FlagKeys.hijriOffsetBd: '$defaultHijriOffsetBd',
    FlagKeys.ramadanStartBd: '',
    FlagKeys.districtOffsets: '{}',
  };

  /// Bangladesh is usually one day behind the tabular calendar (see
  /// HijriDate). Valid range ±[maxHijriOffset].
  static const int defaultHijriOffsetBd = -1;
  static const int maxHijriOffset = 3;

  /// Same limit as the admin prayer-time editor.
  static const int maxOffsetMinutes = 5;

  final bool khatmPlanner;
  final bool tracker;
  final bool duas;
  final bool tasbih;
  final bool qibla;
  final bool last10Nights;
  final bool widget;
  final bool _groupKhatm;
  final bool _trackerSync;
  final bool _googleSignIn;
  final bool _reportButton;
  final bool getAndroidAppBanner;
  final Announcement? announcement;

  /// Turns every online feature off at once.
  final bool emergencyOnlineOff;
  final int hijriOffsetBd;

  /// Announced 1 Ramadan, when it differs from the calculated one.
  final DateTime? ramadanStartBd;

  /// Prayer names an offset may use.
  static const Set<String> prayerNames = {
    'fajr',
    'sunrise',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  };

  /// District id → prayer name → minute offset (Islamic Foundation
  /// calibration).
  final Map<String, Map<String, int>> districtOffsets;

  bool get groupKhatm => _groupKhatm && !emergencyOnlineOff;
  bool get trackerSync => _trackerSync && !emergencyOnlineOff;
  bool get googleSignIn => _googleSignIn && !emergencyOnlineOff;

  /// Can't be off while Group Khatm is on: members must always be able to
  /// report abuse.
  bool get reportButton => (_reportButton || groupKhatm) && !emergencyOnlineOff;

  Map<String, int> offsetsFor(String? districtId) =>
      districtOffsets[districtId] ?? const {};

  static int _hijriOffset(String? raw) {
    final value = int.tryParse(raw?.trim() ?? '');
    if (value == null || value.abs() > maxHijriOffset) {
      return defaultHijriOffsetBd;
    }
    return value;
  }

  /// `YYYY-MM-DD` only; anything else is ignored.
  static DateTime? _date(String? raw) {
    final match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})$',
    ).firstMatch(raw?.trim() ?? '');
    if (match == null) return null;
    final y = int.parse(match[1]!);
    final m = int.parse(match[2]!);
    final d = int.parse(match[3]!);
    final date = DateTime(y, m, d);
    // Reject impossible dates such as 2027-02-31.
    if (date.month != m || date.day != d) return null;
    return date;
  }

  static Announcement? _announcement(String? raw) {
    final json = _jsonObject(raw);
    final bn = json?['bn'];
    final en = json?['en'];
    final lastDay = json?['until'] ?? '';
    if (bn is! String || en is! String || bn.trim().isEmpty) return null;
    final until = lastDay is String ? _date(lastDay) : null;
    // Better no message than one that never ends by mistake.
    if (lastDay != '' && until == null) return null;
    return Announcement(
      bn: bn.trim(),
      en: en.trim().isEmpty ? bn.trim() : en.trim(),
      until: until,
    );
  }

  /// `{"dhaka": {"fajr": -1, "maghrib": 2}, ...}`. A district with any
  /// unknown prayer or out-of-range value is dropped entirely, so a half-valid
  /// entry can't shift only some of its times.
  static Map<String, Map<String, int>> _districtOffsets(String? raw) {
    final json = _jsonObject(raw);
    if (json == null) return const {};
    final result = <String, Map<String, int>>{};
    for (final entry in json.entries) {
      final offsets = _prayerOffsets(entry.value);
      if (offsets != null) result[entry.key] = offsets;
    }
    return Map.unmodifiable(result);
  }

  static Map<String, int>? _prayerOffsets(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final offsets = <String, int>{};
    for (final entry in value.entries) {
      final minutes = entry.value;
      if (!prayerNames.contains(entry.key) || minutes is! int) return null;
      if (minutes.abs() > maxOffsetMinutes) return null;
      offsets[entry.key] = minutes;
    }
    return Map.unmodifiable(offsets);
  }

  static Map<String, dynamic>? _jsonObject(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }
}
