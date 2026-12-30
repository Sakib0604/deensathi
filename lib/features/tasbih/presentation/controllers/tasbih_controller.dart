import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/features/tasbih/data/tasbih_providers.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TasbihView {
  const TasbihView({required this.counter, this.selected = Dhikr.subhanallah});

  final TasbihState counter;
  final Dhikr selected;

  int get count => counter.countOf(selected);
  bool get isDone => counter.isDone(selected);
}

/// The counter: tap, reset, switch dhikr. Saved after every change.
class TasbihController extends Notifier<TasbihView> {
  @override
  TasbihView build() {
    final today = ref.watch(todayProvider);
    final stored = ref
        .watch(tasbihRepositoryProvider)
        .read()
        .fold(onOk: (s) => s, onErr: (_) => null);
    return TasbihView(counter: (stored ?? TasbihState(date: today)).on(today));
  }

  void select(Dhikr dhikr) =>
      state = TasbihView(counter: state.counter, selected: dhikr);

  Future<void> tap() =>
      _save(state.counter.tapped(state.selected, ref.read(todayProvider)));

  Future<void> reset() => _save(state.counter.reset(state.selected));

  Future<void> _save(TasbihState counter) async {
    state = TasbihView(counter: counter, selected: state.selected);
    await ref.read(tasbihRepositoryProvider).save(counter);
  }
}

final tasbihControllerProvider = NotifierProvider<TasbihController, TasbihView>(
  TasbihController.new,
);
