import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/group_khatm/data/repositories/firestore_group_khatm_repository.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/group_khatm_repository.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/hidden_members_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final groupKhatmRepositoryProvider = Provider<GroupKhatmRepository>(
  (ref) => FirestoreGroupKhatmRepository(ref.watch(documentStoreProvider)),
);

/// Set in `bootstrap()` once shared_preferences is ready.
final hiddenMembersRepositoryProvider = Provider<HiddenMembersRepository>(
  (ref) => throw UnimplementedError(
    'hiddenMembersRepositoryProvider is set in bootstrap()',
  ),
);
