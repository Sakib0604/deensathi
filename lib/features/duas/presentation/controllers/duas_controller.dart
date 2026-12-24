import 'package:deensathi/features/duas/data/dua_providers.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All duas, loaded once from the bundled file.
final duasProvider = FutureProvider<List<Dua>>(
  (ref) async =>
      (await ref.watch(duaRepositoryProvider).allDuas()).getOrThrow(),
);

/// One dua by id, or null if there is none.
final duaByIdProvider = Provider.family<AsyncValue<Dua?>, String>(
  (ref, id) => ref
      .watch(duasProvider)
      .whenData((all) => all.where((d) => d.id == id).firstOrNull),
);

/// The chosen tab, and the dua shown in full (null = the tab's first).
class DuasSelection {
  const DuasSelection({this.category = DuaCategory.ramadan, this.duaId});

  final DuaCategory category;
  final String? duaId;

  /// The duas of [category], the open one first.
  ({Dua? open, List<Dua> others}) arrange(List<Dua> all) {
    final inTab = [
      for (final d in all)
        if (d.category == category) d,
    ];
    if (inTab.isEmpty) return (open: null, others: const []);
    final open = inTab.firstWhere(
      (d) => d.id == duaId,
      orElse: () => inTab.first,
    );
    return (
      open: open,
      others: [
        for (final d in inTab)
          if (d.id != open.id) d,
      ],
    );
  }
}

class DuasController extends Notifier<DuasSelection> {
  @override
  DuasSelection build() => const DuasSelection();

  void selectCategory(DuaCategory category) =>
      state = DuasSelection(category: category);

  void open(Dua dua) =>
      state = DuasSelection(category: dua.category, duaId: dua.id);
}

final duasControllerProvider = NotifierProvider<DuasController, DuasSelection>(
  DuasController.new,
);
