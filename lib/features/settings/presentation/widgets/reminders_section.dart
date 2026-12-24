import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_switch_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/settings/presentation/controllers/reminders_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Reminder switches (Android/iOS only), the exact-alarm notice when that
/// permission is missing, and the battery-saver help link on Android.
class RemindersSection extends ConsumerWidget {
  const RemindersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(notificationServiceProvider);
    if (!service.isSupported) return const SizedBox.shrink();

    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final settings = ref.watch(effectiveReminderSettingsProvider);
    final exact = ref.watch(exactAlarmAllowedProvider).value ?? true;
    final controller = ref.read(remindersControllerProvider);

    Future<void> set(ReminderSettings next) async {
      final messenger = ScaffoldMessenger.of(context);
      final message = l10n.settingsReminderDenied;
      if (!await controller.set(next)) {
        messenger.showMessage(message);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionLabel(l10n.settingsRemindersSection),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              AppSwitchRow(
                label: l10n.settingsReminderSehri,
                sub: l10n.settingsReminderSehriSub(
                  n(ReminderSettings.sehriLead.inMinutes),
                ),
                value: settings.sehri,
                isFirst: true,
                onChanged: (v) => set(settings.copyWith(sehri: v)),
              ),
              AppSwitchRow(
                label: l10n.settingsReminderIftar,
                sub: l10n.settingsReminderIftarSub(
                  n(ReminderSettings.iftarLead.inMinutes),
                ),
                value: settings.iftar,
                onChanged: (v) => set(settings.copyWith(iftar: v)),
              ),
              AppSwitchRow(
                label: l10n.settingsReminderPrayers,
                sub: l10n.settingsReminderPrayersSub,
                value: settings.prayers,
                onChanged: (v) => set(settings.copyWith(prayers: v)),
              ),
            ],
          ),
        ),
        if (settings.any && !exact) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            tone: AppCardTone.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText.label(
                  l10n.settingsExactAlarmNotice,
                  color: AppColors.onAccentSoft,
                  weight: FontWeight.w400,
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton.secondary(
                    label: l10n.settingsExactAlarmAllow,
                    size: AppButtonSize.small,
                    onPressed: controller.allowExactAlarms,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (service.needsBatteryHelp) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            tone: AppCardTone.accent,
            onTap: () => context.push(RoutePaths.settingsBattery),
            child: Row(
              children: [
                const Icon(
                  Icons.battery_alert_rounded,
                  color: AppColors.accentText,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.label(
                        l10n.settingsBatteryNotice,
                        color: AppColors.onAccentSoft,
                        weight: FontWeight.w400,
                      ),
                      AppText.label(
                        l10n.settingsBatteryHelpLink,
                        color: AppColors.accentText,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.accentText,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
