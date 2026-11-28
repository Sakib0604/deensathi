import 'package:deensathi/app/app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

/// Shared startup for every flavor. Each flavor passes its own Firebase
/// project's options (staging and prod never share a project).
Future<void> bootstrap({
  required AppConfig config,
  required FirebaseOptions firebaseOptions,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // clean web URLs like /join/ABC123 (no-op on mobile)
  await Firebase.initializeApp(options: firebaseOptions);

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const DeenSathiApp(),
    ),
  );
}
