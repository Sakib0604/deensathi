import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/platform/web_app/web_app.dart';
import 'package:deensathi/features/home/data/home_providers.dart';
import 'package:deensathi/features/home/domain/repositories/closed_cards_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The hint for this visitor, or null. The one about the Android app has its
/// own feature switch.
final activeInstallHintProvider = Provider<InstallHint?>((ref) {
  final hint = ref.watch(installHintProvider);
  final hasAndroidBanner = ref.watch(
    featureFlagsProvider.select((f) => f.getAndroidAppBanner),
  );
  return hint == InstallHint.androidApp && !hasAndroidBanner ? null : hint;
});

/// The hint as a card on Home: gone once closed. More keeps it.
class InstallHintController extends Notifier<InstallHint?> {
  @override
  InstallHint? build() {
    final hint = ref.watch(activeInstallHintProvider);
    final closed = ref
        .watch(closedCardsRepositoryProvider)
        .read(HomeCard.installHint)
        .fold(onOk: (id) => id, onErr: (_) => null);
    return closed == hint?.name ? null : hint;
  }

  Future<void> close() async {
    final id = state?.name;
    if (id == null) return;
    state = null;
    await ref
        .read(closedCardsRepositoryProvider)
        .save(HomeCard.installHint, id);
  }
}

final homeInstallHintProvider =
    NotifierProvider<InstallHintController, InstallHint?>(
      InstallHintController.new,
    );
