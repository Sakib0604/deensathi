import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';
import 'package:deensathi/features/banners/domain/repositories/banner_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsBannerRepository implements BannerRepository {
  const PrefsBannerRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _announcement = 'banners.announcementClosed';
  static const String _getApp = 'banners.getAppClosedOn';
  static const Set<String> keys = {_announcement, _getApp};

  @override
  Result<BannerDismissals> read() {
    try {
      final day = _prefs.getString(_getApp);
      return Ok(
        BannerDismissals(
          announcementKey: _prefs.getString(_announcement),
          getAppDismissedOn: day == null ? null : DateKey.parse(day),
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Banners: $e'));
    }
  }

  @override
  Future<Result<void>> save(BannerDismissals d) async {
    try {
      final key = d.announcementKey;
      final day = d.getAppDismissedOn;
      key == null
          ? await _prefs.remove(_announcement)
          : await _prefs.setString(_announcement, key);
      day == null
          ? await _prefs.remove(_getApp)
          : await _prefs.setString(_getApp, DateKey.of(day));
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Banners: $e'));
    }
  }
}
