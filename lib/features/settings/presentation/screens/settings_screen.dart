import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_switch_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/settings/presentation/widgets/prayer_labels_ext.dart';
import 'package:deensathi/features/settings/presentation/widgets/reminders_section.dart';
import 'package:deensathi/features/settings/presentation/widgets/settings_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final district = ref.watch(selectedDistrictProvider);
    final calc = ref.watch(prayerCalculationSettingsProvider);
    final user = ref.watch(prayerUserSettingsProvider);
    final language = ref.watch(
      appSettingsProvider.select((s) => s.languageCode),
    );
    final crashReports = ref.watch(
      appSettingsProvider.select((s) => s.crashReports),
    );
    void openPrayer() => context.push(RoutePaths.settingsPrayer);

    return SettingsScaffold(
      title: l10n.moreSettings,
      children: [
        AppSectionLabel(l10n.settingsPrayerSection),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              AppNavRow(
                label: l10n.settingsLocation,
                value: district?.name(bangla: bangla),
                isFirst: true,
                onTap: () => context.push(RoutePaths.settingsLocation),
              ),
              AppNavRow(
                label: l10n.settingsMethod,
                value: calc.method.shortLabel(l10n),
                onTap: openPrayer,
              ),
              AppNavRow(
                label: l10n.settingsMadhab,
                value: calc.madhab.label(l10n),
                onTap: openPrayer,
              ),
              AppNavRow(
                label: l10n.settingsAdjust,
                value: user.hasAdjustments
                    ? l10n.settingsAdjustCustom
                    : l10n.settingsAdjustAuto,
                onTap: openPrayer,
              ),
            ],
          ),
        ),
        const RemindersSection(),
        AppSectionLabel(l10n.settingsAppSection),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              AppNavRow(
                label: l10n.settingsLanguage,
                value: language == 'bn'
                    ? l10n.languageBangla
                    : l10n.languageEnglish,
                isFirst: true,
                onTap: () => _chooseLanguage(context, ref),
              ),
              AppNavRow(
                label: l10n.accountTitle,
                onTap: () => context.push(RoutePaths.settingsAccount),
              ),
            ],
          ),
        ),
        if (ref.watch(crashReporterProvider).isSupported) ...[
          AppSectionLabel(l10n.settingsPrivacySection),
          AppCard(
            padding: EdgeInsets.zero,
            child: AppSwitchRow(
              label: l10n.settingsCrashReports,
              sub: l10n.settingsCrashReportsSub,
              value: crashReports,
              isFirst: true,
              onChanged: (v) => ref
                  .read(appSettingsProvider.notifier)
                  .setCrashReports(enabled: v),
            ),
          ),
        ],
      ],
    );
  }

  static Future<void> _chooseLanguage(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final l10n = context.l10n;
          final current = ref.watch(
            appSettingsProvider.select((s) => s.languageCode),
          );
          final notifier = ref.read(appSettingsProvider.notifier);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (code, name, hint) in [
                  ('bn', l10n.languageBangla, l10n.languageBanglaHint),
                  ('en', l10n.languageEnglish, l10n.languageEnglishHint),
                ])
                  ChoiceRow(
                    isSelected: current == code,
                    onTap: () {
                      notifier.setLanguage(code);
                      Navigator.of(context).pop();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(name, weight: FontWeight.w600),
                        AppText.caption(hint, color: AppColors.inkMuted),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
