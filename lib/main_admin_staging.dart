import 'package:deensathi/app/admin/admin_bootstrap.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/firebase_options_staging.dart' as firebase;

Future<void> main() => bootstrapAdmin(
  config: const AppConfig(
    flavor: AppFlavor.staging,
    apiBaseUrl: AppUrls.stagingApiBase,
    webBaseUrl: AppUrls.stagingWebBase,
  ),
  firebaseOptions: firebase.DefaultFirebaseOptions.currentPlatform,
);
