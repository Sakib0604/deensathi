import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Greeting, Hijri date, civil date and the district chip.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.data, this.compact = false});

  final HomeData data;

  /// Leaves out the greeting on short phones.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final locale = Localizations.localeOf(context).toString();
    final district = data.district?.name(bangla: bangla);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact)
                AppText.caption(
                  l10n.welcomeGreeting,
                  color: AppColors.inkMuted,
                ),
              AppText.headline(
                CalendarFormat.hijri(l10n, data.hijri, bangla: bangla),
              ),
              AppText.caption(
                CalendarFormat.longDate(data.date, locale, bangla: bangla),
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
        if (district != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            label: l10n.changeLocation(district),
            button: true,
            excludeSemantics: true,
            child: InkWell(
              onTap: () => context.push(RoutePaths.settingsLocation),
              borderRadius: BorderRadius.circular(
                AppSpacing.minTouchTarget / 2,
              ),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTouchTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(
                    AppSpacing.minTouchTarget / 2,
                  ),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: AppSpacing.lg,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    AppText.label(district),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
