import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/web_app/web_app.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/home/presentation/controllers/install_hint_controller.dart';
import 'package:deensathi/features/home/presentation/install_hint_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// More tab: tools and app pages. Tiles follow the feature switches; tools
/// not built yet show "soon" instead of an empty screen.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final flags = ref.watch(featureFlagsProvider);
    final hint = ref.watch(activeInstallHintProvider);
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);
    final tiles = <_Tile>[
      if (flags.qibla)
        _Tile(Icons.explore_outlined, l10n.moreQibla, route: RoutePaths.qibla),
      if (flags.tasbih)
        _Tile(
          Icons.blur_circular_rounded,
          l10n.moreTasbih,
          route: RoutePaths.tasbih,
        ),
      _Tile(
        Icons.calendar_month_outlined,
        l10n.moreTimetable,
        route: RoutePaths.timetable,
      ),
      if (flags.khatmPlanner)
        _Tile(
          Icons.menu_book_rounded,
          l10n.khatmTitle,
          route: RoutePaths.khatm,
        ),
      _Tile(Icons.calculate_outlined, l10n.moreZakat),
      _Tile(Icons.tune_rounded, l10n.moreSettings, route: RoutePaths.settings),
    ];

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.columnMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(padding),
              children: [
                AppText.headline(l10n.tabMore),
                const SizedBox(height: AppSpacing.md),
                // Rows of two that grow with their text (large system text
                // sizes), rather than a fixed-height grid.
                for (var i = 0; i < tiles.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _TileCard(tile: tiles[i])),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: i + 1 < tiles.length
                                ? _TileCard(tile: tiles[i + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (hint != null)
                        AppNavRow(
                          label: switch (hint) {
                            InstallHint.androidApp => l10n.androidAppTitle,
                            InstallHint.homeScreen => l10n.homeScreenTitle,
                          },
                          isFirst: true,
                          onTap: () => openInstallHint(context, ref, hint),
                        ),
                      if (flags.groupKhatm)
                        AppNavRow(
                          label: l10n.moreGroupKhatm,
                          isFirst: hint == null,
                          onTap: () => context.push(RoutePaths.groups),
                        ),
                      if (flags.googleSignIn)
                        AppNavRow(
                          label: l10n.moreAccount,
                          isFirst: hint == null && !flags.groupKhatm,
                          onTap: () => context.push(RoutePaths.settingsAccount),
                        ),
                      AppNavRow(
                        label: l10n.moreSources,
                        isFirst:
                            hint == null &&
                            !flags.groupKhatm &&
                            !flags.googleSignIn,
                        onTap: () => context.push(RoutePaths.sources),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppText.caption(
                  switch (flags) {
                    _ when flags.trackerSync => l10n.moreFooterSync,
                    _ when flags.groupKhatm => l10n.moreFooterOnline,
                    _ => l10n.moreFooter,
                  },
                  color: AppColors.inkMuted,
                  align: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile {
  const _Tile(this.icon, this.label, {this.route});

  final IconData icon;
  final String label;

  /// Null = not built yet ("soon").
  final String? route;
}

class _TileCard extends StatelessWidget {
  const _TileCard({required this.tile});

  final _Tile tile;

  @override
  Widget build(BuildContext context) {
    final route = tile.route;
    final enabled = route != null;
    return AppCard(
      onTap: enabled ? () => context.push(route) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppSizes.rowIcon,
                height: AppSizes.rowIcon,
                decoration: BoxDecoration(
                  color: enabled ? AppColors.primarySoft : AppColors.divider,
                  borderRadius: AppRadius.inputAll,
                ),
                child: Icon(
                  tile.icon,
                  color: enabled ? AppColors.primary : AppColors.inkMuted,
                ),
              ),
              const Spacer(),
              if (!enabled)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(AppSizes.badgeHeight),
                  ),
                  child: AppText.caption(
                    context.l10n.moreSoon,
                    color: AppColors.accentText,
                    weight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(
            tile.label,
            weight: FontWeight.w700,
            color: enabled ? null : AppColors.inkMuted,
          ),
        ],
      ),
    );
  }
}
