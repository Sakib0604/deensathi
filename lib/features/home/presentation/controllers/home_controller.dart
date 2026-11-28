import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen logic for Home. The widget only displays what this provides.
class HomeController extends AsyncNotifier<PrayerSchedule> {
  @override
  Future<PrayerSchedule> build() async {
    final repository = ref.watch(prayerTimesRepositoryProvider);
    final result = await repository.scheduleFor(DateTime.now());
    return result.getOrThrow(); // a failure becomes the AsyncError state
  }

  void retry() => ref.invalidateSelf();
}

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, PrayerSchedule>(HomeController.new);
