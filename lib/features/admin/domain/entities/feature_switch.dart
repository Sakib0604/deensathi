import 'package:deensathi/core/config/app_flags.dart';

/// Where a switch works. iOS joins when the iOS app does.
enum SwitchPlatform { android, web }

/// Every switch the owner can move, equal to `firebase/switches.json`, which
/// the publishing job reads (a test compares them). Prayer times, reminders
/// and the Quran reader can't be switched off, so they aren't here. The report
/// button has no switch of its own: it always follows Group Khatm.
enum FeatureSwitch {
  khatmPlanner(FlagKeys.khatmPlanner),
  tracker(FlagKeys.tracker),
  duas(FlagKeys.duas),
  tasbih(FlagKeys.tasbih),
  qibla(FlagKeys.qibla),
  last10Nights(FlagKeys.last10Nights),
  widget(FlagKeys.widget, platforms: {SwitchPlatform.android}),
  groupKhatm(FlagKeys.groupKhatm, isGradual: true),
  googleSignIn(FlagKeys.googleSignIn),
  trackerSync(FlagKeys.trackerSync),
  getAndroidAppBanner(
    FlagKeys.getAndroidAppBanner,
    platforms: {SwitchPlatform.web},
  );

  const FeatureSwitch(
    this.key, {
    this.platforms = const {SwitchPlatform.android, SwitchPlatform.web},
    this.isGradual = false,
  });

  /// The Remote Config parameter.
  final String key;
  final Set<SwitchPlatform> platforms;

  /// Can be given to some of the people first.
  final bool isGradual;

  static const List<int> steps = [0, 5, 20, 50, 100];
}

class SwitchChange {
  const SwitchChange(this.feature, this.platform, this.from, this.to);

  final FeatureSwitch feature;
  final SwitchPlatform platform;
  final int from;
  final int to;
}

/// Every switch on every platform: the percentage of people who have it.
class SwitchValues {
  const SwitchValues._(this._percent);

  /// What the app does when nothing was ever published.
  factory SwitchValues.builtIn() => SwitchValues._({
    for (final f in FeatureSwitch.values)
      for (final p in f.platforms)
        (f, p): AppFlags.defaultValues[f.key] == 'true' ? 100 : 0,
  });

  /// From `{"feature_duas": {"android": 100, "web": 0}}`. Anything missing
  /// or odd keeps its built-in value.
  factory SwitchValues.fromJson(Object? json) => SwitchValues._({
    for (final MapEntry(key: (f, p), :value)
        in SwitchValues.builtIn()._percent.entries)
      (f, p): _percentIn(json, f, p) ?? value,
  });

  static int? _percentIn(Object? json, FeatureSwitch f, SwitchPlatform p) {
    final on = json is Map ? json[f.key] : null;
    final n = on is Map ? on[p.name] : null;
    return n is int && n >= 0 && n <= 100 ? n : null;
  }

  final Map<(FeatureSwitch, SwitchPlatform), int> _percent;

  int of(FeatureSwitch f, SwitchPlatform p) => _percent[(f, p)] ?? 0;

  SwitchValues set(FeatureSwitch f, SwitchPlatform p, int percent) =>
      SwitchValues._({..._percent, (f, p): percent});

  List<SwitchChange> changesTo(SwitchValues next) => [
    for (final MapEntry(key: (f, p), :value) in _percent.entries)
      if (next.of(f, p) != value) SwitchChange(f, p, value, next.of(f, p)),
  ];

  Map<String, Map<String, int>> toJson() => {
    for (final f in FeatureSwitch.values)
      f.key: {for (final p in f.platforms) p.name: of(f, p)},
  };
}

enum RequestState { queued, publishing, published, refused, withdrawn }

/// The owner's latest wish.
class SwitchRequest {
  const SwitchRequest({
    required this.values,
    required this.state,
    required this.at,
    this.refusal,
  });

  final SwitchValues values;
  final RequestState state;
  final DateTime at;

  /// Why the job refused it.
  final String? refusal;
}

/// Everything the switches page shows.
class SwitchBoard {
  const SwitchBoard({
    this.live,
    this.previous,
    this.publishedAt,
    this.request,
    this.isOnlineOff,
    this.isOnlineOffInApp = false,
  });

  /// What the job published last; null before the first time.
  final SwitchValues? live;

  /// What was live before that, to go back to.
  final SwitchValues? previous;
  final DateTime? publishedAt;
  final SwitchRequest? request;

  /// The emergency switch on the server; null before the first publishing,
  /// when nothing online works anyway.
  final bool? isOnlineOff;

  /// The emergency switch as the app knows it: it follows with the job.
  final bool isOnlineOffInApp;

  bool get isQueued => request?.state == RequestState.queued;
  bool get isAppBehind =>
      isOnlineOff != null && isOnlineOff != isOnlineOffInApp;
  SwitchValues get current => live ?? SwitchValues.builtIn();

  /// What the page starts from.
  SwitchValues get shown => isQueued ? request!.values : current;
}
