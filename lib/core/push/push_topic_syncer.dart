import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:deensathi/core/push/push_topics.dart';
import 'package:flutter/foundation.dart';

/// Puts the phone on exactly the wanted topics, one change at a time. Runs
/// on every launch: repeating a subscription is harmless, and it repairs a
/// restored backup or an earlier failure.
class PushTopicSyncer {
  PushTopicSyncer(this._service);

  final PushService _service;
  Set<String> _wanted = const {};
  Future<void>? _running;

  Future<void> sync(Set<String> wanted) {
    _wanted = wanted;
    return _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    Set<String>? done;
    try {
      while (!identical(done, _wanted)) {
        final target = _wanted;
        if (target.isEmpty) return;
        await _service.start();
        for (final topic in PushTopics.all) {
          if (!identical(target, _wanted)) break; // changed meanwhile
          await (target.contains(topic)
              ? _service.subscribe(topic)
              : _service.unsubscribe(topic));
        }
        done = target;
      }
    } on Object catch (e) {
      // Offline or no Play services: the next launch tries again.
      debugPrint('Push topics not updated: $e');
    }
  }
}
