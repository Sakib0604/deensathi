import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One shared [ApiClient] for the whole app, pointed at the right server for
/// the current flavor. Repositories get it with `ref.watch(apiClientProvider)`.
final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return ApiClient(baseUrl: config.apiBaseUrl);
});
