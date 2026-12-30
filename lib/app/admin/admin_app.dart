import 'package:deensathi/app/admin/admin_router.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/theme/app_theme.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The admin panel: its own web build, never part of the app people install.
class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: AdminText.appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    routerConfig: ref.watch(adminRouterProvider),
    // The shared widgets have a few texts of their own ("Try again").
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
  );
}
