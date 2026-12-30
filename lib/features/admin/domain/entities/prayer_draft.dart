import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// Minute offsets for one district; prayers without one are missing.
typedef Offsets = Map<Prayer, int>;

class OffsetChange {
  const OffsetChange(this.prayer, this.from, this.to);

  final Prayer prayer;
  final int from;
  final int to;
}

/// What the app gets from the prayer-time editor: corrections per district,
/// and the announced start of Ramadan (null = calculated by the app).
class PrayerValues {
  const PrayerValues({this.offsets = const {}, this.ramadanStart});

  /// Anything odd is left out: the same limits as the app.
  factory PrayerValues.fromJson(Object? json) {
    final offsets = json is Map ? json['offsets'] : null;
    final start = json is Map ? json['ramadanStart'] : null;
    return PrayerValues(
      offsets: {
        if (offsets is Map)
          for (final MapEntry(key: district, value: on) in offsets.entries)
            if (district is String && on is Map)
              if (_offsets(on) case final clean when clean.isNotEmpty)
                district: clean,
      },
      ramadanStart: start is String ? DateKey.parse(start) : null,
    );
  }

  static const int maxMinutes = AppFlags.maxOffsetMinutes;

  /// District id → offsets.
  final Map<String, Offsets> offsets;
  final DateTime? ramadanStart;

  static Offsets _offsets(Map<Object?, Object?> json) => {
    for (final p in Prayer.values)
      if (json[p.name] case final int n when n != 0 && n.abs() <= maxMinutes)
        p: n,
  };

  int of(String district, Prayer p) => offsets[district]?[p] ?? 0;

  PrayerValues set(String district, Prayer p, int minutes) {
    final next = {
      ...?offsets[district],
      p: minutes.clamp(-maxMinutes, maxMinutes),
    }..removeWhere((_, n) => n == 0);
    return PrayerValues(
      offsets: {...offsets, district: next}..removeWhere((_, on) => on.isEmpty),
      ramadanStart: ramadanStart,
    );
  }

  PrayerValues withRamadanStart(DateTime? start) =>
      PrayerValues(offsets: offsets, ramadanStart: start);

  /// District id → what is different in [next].
  Map<String, List<OffsetChange>> changesTo(PrayerValues next) => {
    for (final district in {...offsets.keys, ...next.offsets.keys})
      if ([
            for (final p in Prayer.values)
              if (of(district, p) != next.of(district, p))
                OffsetChange(p, of(district, p), next.of(district, p)),
          ]
          case final changes when changes.isNotEmpty)
        district: changes,
  };

  bool isSameAs(PrayerValues other) =>
      ramadanStart == other.ramadanStart && changesTo(other).isEmpty;

  Map<String, Object?> toJson() => {
    'offsets': {
      for (final MapEntry(key: district, value: on) in offsets.entries)
        district: {for (final e in on.entries) e.key.name: e.value},
    },
    'ramadanStart': switch (ramadanStart) {
      final start? => DateKey.of(start),
      null => '',
    },
  };

  /// The only starts that can be announced: a day around the calculated one
  /// (7–9 February 2027). The job checks the same.
  static List<DateTime> ramadanChoices(DateTime today) {
    final start = RamadanPeriod.currentOrNext(today, dayOffset: 0).start;
    return [
      for (final shift in const [-1, 0, 1])
        DateTime(start.year, start.month, start.day + shift),
    ];
  }
}

enum DraftState {
  draft,
  approved,
  rejected,
  withdrawn,

  /// The job has taken it and is about to finish.
  publishing,
  published,
  refused,
}

class PrayerDraft {
  const PrayerDraft({
    required this.id,
    required this.values,
    required this.state,
    required this.byUid,
    required this.at,
    this.refusal,
  });

  final String id;
  final PrayerValues values;
  final DraftState state;
  final String byUid;
  final DateTime at;

  /// Why the job refused it.
  final String? refusal;

  bool get isWaiting =>
      state == DraftState.draft || state == DraftState.approved;

  /// Never the person who made it. The rules and the job check this too.
  bool canBeReviewedBy(Staff staff) =>
      state == DraftState.draft &&
      (staff.role?.canReviewPrayerTimes ?? false) &&
      staff.uid != byUid;
}

/// Everything the prayer-times pages show.
class PrayerBoard {
  const PrayerBoard({this.live, this.previous, this.publishedAt, this.draft});

  /// What the job published last; null before the first time.
  final PrayerValues? live;
  final PrayerValues? previous;
  final DateTime? publishedAt;
  final PrayerDraft? draft;

  bool get isWaiting => draft?.isWaiting ?? false;
  PrayerValues get current => live ?? const PrayerValues();
  PrayerValues get shown => isWaiting ? draft!.values : current;
}
