import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/admin/data/repositories/firebase_staff_auth_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_banner_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_moderation_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_prayer_draft_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_push_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_switches_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/banner_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/prayer_draft_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/push_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/staff_auth_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/switches_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final staffAuthRepositoryProvider = Provider<StaffAuthRepository>(
  (ref) => const FirebaseStaffAuthRepository(),
);

final moderationRepositoryProvider = Provider<ModerationRepository>(
  (ref) => FirestoreModerationRepository(ref.watch(documentStoreProvider)),
);

final switchesRepositoryProvider = Provider<SwitchesRepository>(
  (ref) => FirestoreSwitchesRepository(ref.watch(documentStoreProvider)),
);

final prayerDraftRepositoryProvider = Provider<PrayerDraftRepository>(
  (ref) => FirestorePrayerDraftRepository(ref.watch(documentStoreProvider)),
);

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => FirestorePushRepository(ref.watch(documentStoreProvider)),
);

final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => FirestoreBannerRepository(ref.watch(documentStoreProvider)),
);

/// The app's own prayer-time calculation. Set in `bootstrapAdmin()`, because
/// features don't use each other's data layer.
typedef PrayerCalculator =
    PrayerTimesRepository Function(PrayerLocation, PrayerCalculationSettings);

final prayerCalculatorProvider = Provider<PrayerCalculator>(
  (ref) => throw UnimplementedError(
    'prayerCalculatorProvider is set in bootstrapAdmin()',
  ),
);
