import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';

abstract interface class PrayerUserSettingsRepository {
  Result<PrayerUserSettings> read();

  Future<Result<void>> save(PrayerUserSettings settings);
}
