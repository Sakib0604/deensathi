import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ticks once a second. Widgets showing a live countdown watch this, so only
/// they rebuild every second, not the whole screen.
final clockProvider = StreamProvider<DateTime>((ref) {
  return Stream<DateTime>.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now(),
  );
});
