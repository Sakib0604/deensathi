import 'package:deensathi/app/app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

/// Shared startup for every flavor.
// TODO(week2): add firebase_core, generate firebase_options_<flavor>.dart with
// `flutterfire configure`, and call Firebase.initializeApp here.
Future<void> bootstrap({required AppConfig config}) async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // clean web URLs like /join/ABC123 (no-op on mobile)

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const DeenSathiApp(),
    ),
  );
}
