import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';

/// What this phone remembers about syncing the tracker.
class TrackerSync {
  const TrackerSync({this.isOn = false, this.session, this.changed = const {}});

  /// Switched on by the user on this phone.
  final bool isOn;

  /// Which online copy this phone was last in step with; null before the
  /// first time. Switching sync off and on again starts a new copy.
  final String? session;

  /// Ticks set or taken away here that the online copy hasn't got yet.
  final Set<Tick> changed;

  TrackerSync withChange(Tick tick) =>
      TrackerSync(isOn: isOn, session: session, changed: {...changed, tick});

  /// After [sent] arrived. A tick changed again meanwhile still has to go.
  TrackerSync afterSending(Map<Tick, bool> sent, TrackerLog now) => TrackerSync(
    isOn: isOn,
    session: session,
    changed: {
      for (final t in changed)
        if (sent[t] != now.has(t)) t,
    },
  );
}

/// The online copy.
class OnlineTracker {
  const OnlineTracker({required this.session, required this.ticks});

  final String session;
  final Set<Tick> ticks;

  /// This phone's log and memory in step with this copy. A copy this phone
  /// doesn't know can only add ticks: everything ticked here counts as new.
  (TrackerLog, TrackerSync) mergeInto(TrackerLog log, TrackerSync sync) {
    final changed = sync.session == session ? sync.changed : log.ticks;
    return (
      log.mergedWith(ticks, changedHere: changed),
      TrackerSync(isOn: sync.isOn, session: session, changed: changed),
    );
  }
}
