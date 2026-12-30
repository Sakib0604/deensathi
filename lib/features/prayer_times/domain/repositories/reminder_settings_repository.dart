import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';

abstract interface class ReminderSettingsRepository {
  Result<ReminderSettings> read();

  Future<Result<void>> save(ReminderSettings settings);
}
