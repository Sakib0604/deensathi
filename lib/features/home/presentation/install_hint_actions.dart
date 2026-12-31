import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/platform/web_app/web_app.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Leads to the Android app's store page or to the iPhone guide.
Future<void> openInstallHint(
  BuildContext context,
  WidgetRef ref,
  InstallHint hint,
) async {
  if (hint == InstallHint.homeScreen) {
    await context.push(RoutePaths.install);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.linkOpenFailed;
  final opened = await ref.read(linkOpenerProvider).open(AppUrls.playStore);
  if (!opened && messenger.mounted) messenger.showMessage(failed);
}
