import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/presentation/controllers/quran_controllers.dart';
import 'package:deensathi/features/settings/presentation/widgets/settings_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Required attributions (Tanzil CC BY 3.0, QuranEnc terms) with versions
/// read from the bundled data, so they are always the shipped ones.
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final translations =
        ref.watch(quranIndexProvider).value?.translations ??
        const <TranslationInfo>[];
    final bangla = translations.where((t) => t.language == 'bn');
    final english = translations.where((t) => t.language == 'en');

    return SettingsScaffold(
      title: l10n.sourcesTitle,
      children: [
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Entry(
                heading: l10n.sourcesQuranArabic,
                title: l10n.sourcesTanzilTitle,
                detail: l10n.sourcesTanzil,
                link: AppUrls.tanzil,
                isFirst: true,
              ),
              for (final t in bangla)
                _translation(context, t, l10n.sourcesBanglaTranslations),
              for (final t in english)
                _translation(context, t, l10n.sourcesEnglishTranslation),
              _Entry(
                heading: '',
                title: l10n.sourcesReportErrors,
                link: AppUrls.quranEnc,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Entry(
                heading: l10n.sourcesPrayerTimes,
                title: l10n.sourcesPrayerTimesBody,
                isFirst: true,
              ),
              _Entry(
                heading: l10n.sourcesDistricts,
                title: l10n.sourcesDistrictsBody,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // TODO(week3): open in the browser once the privacy page is on
              // Hosting (and a link-opening package is approved).
              _Entry(
                heading: l10n.sourcesPrivacy,
                title: AppUrls.privacyPolicy,
                isFirst: true,
              ),
              AppNavRow(
                label: l10n.sourcesLicenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appName,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppText.caption(
          l10n.sourcesFooter,
          color: AppColors.inkMuted,
          align: TextAlign.center,
        ),
      ],
    );
  }

  static Widget _translation(
    BuildContext context,
    TranslationInfo t,
    String heading,
  ) {
    final l10n = context.l10n;
    return _Entry(
      heading: heading,
      title: t.name,
      detail: l10n.sourcesTranslationLine(
        t.publisher,
        t.version.withDigits(bangla: context.isBangla),
      ),
    );
  }
}

/// One attribution: small heading, name, detail line, link shown as text
/// (selectable) so it can be copied.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.heading,
    required this.title,
    this.detail,
    this.link,
    this.isFirst = false,
  });

  final String heading;
  final String title;
  final String? detail;
  final String? link;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: isFirst
            ? null
            : const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading.isNotEmpty)
            AppText.caption(
              heading,
              color: AppColors.inkMuted,
              weight: FontWeight.w700,
            ),
          AppText(title),
          if (detail != null)
            AppText.caption(detail!, color: AppColors.inkMuted),
          if (link != null)
            SelectableText(
              link!,
              style: AppTextStyles.label.copyWith(color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
