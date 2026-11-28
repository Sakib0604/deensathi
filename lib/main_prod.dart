import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/bootstrap.dart';
import 'package:deensathi/core/constants/app_urls.dart';

Future<void> main() => bootstrap(
  config: const AppConfig(
    flavor: AppFlavor.prod,
    apiBaseUrl: AppUrls.prodApiBase,
  ),
);
