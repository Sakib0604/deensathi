import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/admin/data/repositories/firebase_staff_auth_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_moderation_repository.dart';
import 'package:deensathi/features/admin/data/repositories/firestore_switches_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/staff_auth_repository.dart';
import 'package:deensathi/features/admin/domain/repositories/switches_repository.dart';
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
