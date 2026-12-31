import 'package:deensathi/features/banners/domain/repositories/banner_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => throw UnimplementedError(
    'bannerRepositoryProvider is set in bootstrap()',
  ),
);
