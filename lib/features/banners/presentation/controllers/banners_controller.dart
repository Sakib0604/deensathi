import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/platform/install/install_platform.dart';
import 'package:deensathi/features/banners/data/banner_providers.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The banners Home shows now.
class HomeBanners {
  const HomeBanners({this.announcement, this.getApp = false});

  /// Null when there is none, or this one was closed.
  final Announcement? announcement;
  final bool getApp;

  bool get isEmpty => announcement == null && !getApp;
}

class BannersController extends Notifier<HomeBanners> {
  late BannerDismissals _dismissals;

  @override
  HomeBanners build() {
    _dismissals = ref
        .watch(bannerRepositoryProvider)
        .read()
        .fold(onOk: (d) => d, onErr: (_) => const BannerDismissals());
    final announcement = ref.watch(
      featureFlagsProvider.select((f) => f.announcement),
    );
    final switchedOn = ref.watch(
      featureFlagsProvider.select((f) => f.getAndroidAppBanner),
    );
    final platform = ref.watch(installPlatformProvider);
    final today = ref.watch(todayProvider);
    return HomeBanners(
      announcement: BannerRules.showAnnouncement(announcement, _dismissals)
          ? announcement
          : null,
      getApp: BannerRules.showGetApp(
        switchedOn: switchedOn,
        platform: platform,
        dismissals: _dismissals,
        today: today,
      ),
    );
  }

  Future<void> closeAnnouncement() async {
    final shown = state.announcement;
    if (shown == null) return;
    await _save(
      BannerDismissals(
        announcementKey: BannerRules.keyOf(shown),
        getAppDismissedOn: _dismissals.getAppDismissedOn,
      ),
    );
  }

  Future<void> closeGetApp() => _save(
    BannerDismissals(
      announcementKey: _dismissals.announcementKey,
      getAppDismissedOn: ref.read(todayProvider),
    ),
  );

  Future<void> _save(BannerDismissals next) async {
    await ref.read(bannerRepositoryProvider).save(next);
    ref.invalidateSelf();
  }
}

final bannersControllerProvider =
    NotifierProvider<BannersController, HomeBanners>(BannersController.new);
