import 'package:deensathi/app/admin/admin_app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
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
  final districts = await AssetDistrictRepository(
    loadJson: () => rootBundle.loadString(AssetDistrictRepository.assetPath),
  ).allDistricts();
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        districtsProvider.overrideWithValue(
          districts.fold(onOk: (list) => list, onErr: (_) => const []),
        ),
        prayerCalculatorProvider.overrideWithValue(
          (location, settings) => AdhanPrayerTimesRepository(
            location: location,
            settings: settings,
          ),
        ),
      ],
      child: const AdminApp(),
    ),
  );
}
