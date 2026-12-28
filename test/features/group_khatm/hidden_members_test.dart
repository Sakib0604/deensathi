import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/data/repositories/prefs_hidden_members_repository.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/hidden_members_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

class _BrokenRepository extends InMemoryHiddenMembersRepository {
  @override
  Future<Result<void>> save(Set<String> next) async =>
      const Err(AppFailure(FailureType.unknown));
}

void main() {
  test('kept in shared_preferences', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: PrefsHiddenMembersRepository.keys,
      ),
    );
    final repo = PrefsHiddenMembersRepository(prefs);
    expect(repo.read().getOrThrow(), isEmpty);
    await repo.save({'a', 'b'});
    expect(repo.read().getOrThrow(), {'a', 'b'});
  });

  test('hide and show; a failed save changes nothing', () async {
    ProviderContainer start(InMemoryHiddenMembersRepository repo) {
      final c = ProviderContainer(
        overrides: [hiddenMembersRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final repo = InMemoryHiddenMembersRepository();
    final c = start(repo);
    final hidden = c.read(hiddenMembersProvider.notifier);
    await hidden.hide('a');
    await hidden.hide('b');
    await hidden.show('a');
    expect(c.read(hiddenMembersProvider), {'b'});
    expect(repo.uids, {'b'});

    final broken = start(_BrokenRepository());
    final result = await broken.read(hiddenMembersProvider.notifier).hide('a');
    expect(result, isA<Err<void>>());
    expect(broken.read(hiddenMembersProvider), isEmpty);
  });
}
