import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/platform/install/install_platform.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const notice = Announcement(bn: 'ঈদ মোবারক', en: 'Eid Mubarak');

  group('announcement', () {
    test('shown until this exact text is closed', () {
      expect(
        BannerRules.showAnnouncement(notice, const BannerDismissals()),
        isTrue,
      );
      final closed = BannerDismissals(
        announcementKey: BannerRules.keyOf(notice),
      );
      expect(BannerRules.showAnnouncement(notice, closed), isFalse);
      const next = Announcement(bn: 'রমজান মোবারক', en: 'Ramadan Mubarak');
      expect(BannerRules.showAnnouncement(next, closed), isTrue);
      expect(BannerRules.showAnnouncement(null, closed), isFalse);
    });

    test('key is stable and short', () {
      expect(BannerRules.keyOf(notice), BannerRules.keyOf(notice));
      expect(BannerRules.keyOf(notice), hasLength(8));
      expect(
        BannerRules.keyOf(notice),
        isNot(
          BannerRules.keyOf(const Announcement(bn: 'ঈদ মোবারক', en: 'Eid')),
        ),
      );
    });
  });

  group('get the Android app', () {
    final today = DateTime(2027, 1, 20);
    bool show({
      bool on = true,
      InstallPlatform platform = InstallPlatform.androidBrowser,
      DateTime? closedOn,
    }) => BannerRules.showGetApp(
      switchedOn: on,
      platform: platform,
      dismissals: BannerDismissals(getAppDismissedOn: closedOn),
      today: today,
    );

    test('only in an Android browser, and only while switched on', () {
      expect(show(), isTrue);
      expect(show(on: false), isFalse);
      expect(show(platform: InstallPlatform.app), isFalse);
      expect(show(platform: InstallPlatform.iphoneBrowser), isFalse);
      expect(show(platform: InstallPlatform.desktopBrowser), isFalse);
    });

    test('comes back 14 days after it was closed', () {
      expect(show(closedOn: DateTime(2027, 1, 7)), isFalse); // 13 days
      expect(show(closedOn: DateTime(2027, 1, 6)), isTrue); // 14 days
    });
  });

  test('install platform from the browser', () {
    expect(detectInstallPlatform(isWeb: false), InstallPlatform.app);
    expect(
      detectInstallPlatform(isWeb: true, platform: TargetPlatform.android),
      InstallPlatform.androidBrowser,
    );
    expect(
      detectInstallPlatform(isWeb: true, platform: TargetPlatform.iOS),
      InstallPlatform.iphoneBrowser,
    );
    expect(
      detectInstallPlatform(isWeb: true, platform: TargetPlatform.macOS),
      InstallPlatform.desktopBrowser,
    );
  });
}
