import 'package:deensathi/app/admin/admin_bootstrap.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/firebase_options_prod.dart' as firebase;

Future<void> main() => bootstrapAdmin(
  config: const AppConfig(
    flavor: AppFlavor.prod,
    apiBaseUrl: AppUrls.prodApiBase,
    webBaseUrl: AppUrls.prodWebBase,
  ),
  firebaseOptions: firebase.DefaultFirebaseOptions.currentPlatform,
);
