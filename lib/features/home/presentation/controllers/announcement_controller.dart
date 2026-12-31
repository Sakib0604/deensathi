import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/features/home/data/home_providers.dart';
import 'package:deensathi/features/home/domain/repositories/closed_cards_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The announcement to show on Home now, or null: none, over, or closed.
class AnnouncementController extends Notifier<Announcement?> {
  @override
  Announcement? build() {
    final announcement = ref.watch(
      featureFlagsProvider.select((f) => f.announcement),
    );
    if (announcement == null) return null;
    if (!announcement.isShownOn(ref.watch(todayProvider))) return null;
    final closed = ref
        .watch(closedCardsRepositoryProvider)
        .read(HomeCard.announcement)
        .fold(onOk: (id) => id, onErr: (_) => null);
    return closed == announcement.id ? null : announcement;
  }

  /// If saving fails it only comes back at the next start.
  Future<void> close() async {
    final id = state?.id;
    if (id == null) return;
    state = null;
    await ref
        .read(closedCardsRepositoryProvider)
        .save(HomeCard.announcement, id);
  }
}

final announcementProvider =
    NotifierProvider<AnnouncementController, Announcement?>(
      AnnouncementController.new,
    );
