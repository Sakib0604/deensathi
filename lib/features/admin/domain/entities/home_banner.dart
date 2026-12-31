import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';

/// A message at the top of everybody's Home.
class HomeBanner {
  const HomeBanner({this.bn = '', this.en = '', this.until});

  /// Takes the message away.
  static const HomeBanner none = HomeBanner();

  /// Counted like the rules and the job do. Longer texts push the prayer
  /// times off a small screen.
  static const int maxLength = 200;

  /// How many days after today it can stay; null: until it is taken away.
  static const List<int?> durations = [1, 3, 7, null];

  static DateTime? lastDay(DateTime today, int? days) =>
      days == null ? null : DateTime(today.year, today.month, today.day + days);

  final String bn;

  /// Empty: people who use English see the Bangla text.
  final String en;

  /// The last day it is shown.
  final DateTime? until;

  bool get isNone => bn.trim().isEmpty;
  bool get isReady => !isNone && fits(bn) && fits(en);

  static bool fits(String text) => text.trim().length <= maxLength;
}

class BannerRequest {
  const BannerRequest({
    required this.banner,
    required this.state,
    required this.at,
    this.refusal,
  });

  final HomeBanner banner;
  final RequestState state;
  final DateTime at;

  /// Why the job refused it.
  final String? refusal;
}

/// Everything the banner page shows.
class BannerBoard {
  const BannerBoard({this.live = HomeBanner.none, this.request});

  /// What the job published last.
  final HomeBanner live;
  final BannerRequest? request;

  /// What people see on [today].
  HomeBanner shownOn(DateTime today) => switch (live.until) {
    final until? when today.isAfter(until) => HomeBanner.none,
    _ => live,
  };
}
