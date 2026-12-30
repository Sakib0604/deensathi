import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One group, live. Fails with `forbidden` or `notFound` when the user is no
/// longer in it.
final groupProvider = StreamProvider.autoDispose.family<GroupKhatm, String>(
  (ref, id) => ref
      .watch(groupKhatmRepositoryProvider)
      .watchGroup(id)
      .map((result) => result.getOrThrow()),
  retry: (_, _) => null,
);

/// The deadlines that can be chosen today, and the moment each one ends.
final groupDeadlinesProvider = Provider<Map<GroupDeadline, DateTime>>((ref) {
  final today = ref.watch(todayProvider);
  final ramadanLastDay = ref.watch(ramadanPeriodProvider).end;
  return {
    for (final d in GroupDeadline.values)
      d: ?d.endsAt(now: today, ramadanLastDay: ramadanLastDay),
  };
});
