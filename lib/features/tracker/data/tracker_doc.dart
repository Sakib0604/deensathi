import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';

/// `users/{uid}/tracker/{yyyy-mm}`: `{ticks: {"09_fast": true, ...}}`. Flat,
/// so the security rules can check every key.
abstract final class TrackerDoc {
  static String user(String uid) => 'users/$uid';
  static String months(String uid) => 'users/$uid/tracker';

  static List<DocWrite> changes(String uid, Map<Tick, bool> ticks) {
    final byMonth = <String, Map<String, Object?>>{};
    for (final MapEntry(key: (date, item), value: isOn) in ticks.entries) {
      final key = DateKey.of(date);
      (byMonth[key.substring(0, 7)] ??=
          {})['ticks.${key.substring(8)}_${item.id}'] = isOn
          ? true
          : const RemoveField();
    }
    return [
      for (final MapEntry(key: month, value: fields) in byMonth.entries)
        DocMerge('${months(uid)}/$month', fields),
    ];
  }

  /// Anything odd, or from a newer version, is skipped.
  static Set<Tick> ticks(StoredDoc doc) => {
    if (doc.data['ticks'] case final Map<Object?, Object?> ticks)
      for (final MapEntry(:key, :value) in ticks.entries)
        if (value == true)
          if ('$key'.split('_') case [final day, final id])
            if ((DateKey.parse('${doc.id}-$day'), TrackerItem.fromId(id)) case (
              final date?,
              final item?,
            ))
              (date, item),
  };
}
