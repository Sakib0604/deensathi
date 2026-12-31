import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';

/// Texts of the switches page (English only, like [AdminText]).
abstract final class SwitchesText {
  static const intro =
      'Prayer times, reminders and the Quran reader are always on.';
  static const neverPublished =
      'Nothing has been published from here yet. These are the values built '
      'into the app.';
  static String live(DateTime at) => 'Live since ${AdminText.date(at)}.';

  static const queuedTitle = 'Waiting to be published';
  static const queuedBody =
      'The job publishes this at 8:37 PM Bangladesh time. To publish sooner, '
      'open the publishing page and choose “Run workflow”.';
  static const publishNow = 'Open publishing page';
  static const withdraw = 'Withdraw';
  static const publishingTitle = 'Publishing has started';
  static const publishingBody =
      "The job hasn't finished. It tries again on its next run. A new request "
      'replaces this one.';
  static const refusedTitle = 'The job refused the last request';

  static const goBack = 'Bring back the previous values';

  static const onlineTitle = 'Emergency';
  static const onlineUnknown =
      'Nothing online works until the first publishing, so there is nothing '
      'to stop.';
  static const onlineRunning =
      'Stops Group Khatm and tracker sync on the server at once. Use it when '
      'something is wrong.';
  static const onlineStopped = 'Everything online is stopped.';
  static const onlineBehind =
      'The app learns this with the next publishing. Until then people see '
      'the old state.';
  static const stop = 'Stop everything online';
  static const stopBody =
      'Nobody can create or join groups, take juz or sync the tracker until '
      'you allow it again. Leaving a group, switching sync off and deleting '
      'an account still work.';
  static const allow = 'Allow online features';
  static const allowBody =
      'Group Khatm and tracker sync work again for everyone who has them.';

  static const groupKhatmTitle = 'Group Khatm';
  static const groupKhatmBody =
      'Who sees it. The report button comes with it. Someone invited by a '
      "friend can't join until they have it too.";
  static const trackerSyncSub = 'Needs Google sign-in';
  static const bannerSub = 'Shown in browsers on Android phones';

  static String platform(SwitchPlatform p) => switch (p) {
    SwitchPlatform.android => 'Android app',
    SwitchPlatform.web => 'Web app',
  };

  static String feature(FeatureSwitch f) => switch (f) {
    FeatureSwitch.khatmPlanner => 'Khatm planner',
    FeatureSwitch.tracker => 'Ramadan tracker',
    FeatureSwitch.duas => 'Duas',
    FeatureSwitch.tasbih => 'Tasbih',
    FeatureSwitch.qibla => 'Qibla',
    FeatureSwitch.last10Nights => 'Last 10 nights',
    FeatureSwitch.widget => 'Home-screen widget',
    FeatureSwitch.groupKhatm => 'Group Khatm',
    FeatureSwitch.googleSignIn => 'Google sign-in',
    FeatureSwitch.trackerSync => 'Tracker sync',
    FeatureSwitch.getAndroidAppBanner => '“Get the Android app” banner',
  };

  static String percent(int n) => switch (n) {
    0 => 'Off',
    100 => 'On',
    _ => '$n%',
  };

  static String change(SwitchChange c) =>
      '${feature(c.feature)}, ${platform(c.platform)}: '
      '${percent(c.from)} → ${percent(c.to)}';

  static String queue(int n) => n == 1 ? 'Queue 1 change' : 'Queue $n changes';
  static const queueTitle = 'Queue for publishing?';
  static const queueAction = 'Queue';
  static const discard = 'Discard';
}
