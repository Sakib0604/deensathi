import 'package:deensathi/app/admin/admin_app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

/// Startup of the admin panel. Build it with
/// `flutter build web -t lib/main_admin_staging.dart`.
Future<void> bootstrapAdmin({
  required AppConfig config,
  required FirebaseOptions firebaseOptions,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const AdminApp(),
    ),
  );
}
