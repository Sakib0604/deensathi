import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppFlavor { staging, prod }

class AppConfig {
  const AppConfig({required this.flavor, required this.apiBaseUrl});

  final AppFlavor flavor;
  final String apiBaseUrl;

  bool get isProd => flavor == AppFlavor.prod;
}

/// Set once at startup in `bootstrap()`; read anywhere with `ref.watch`.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider is set in bootstrap()'),
);
