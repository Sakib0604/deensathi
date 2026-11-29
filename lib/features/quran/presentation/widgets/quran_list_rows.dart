import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter/material.dart';

/// One row: number tile, title, subtitle, optional Arabic name.
class QuranListRow extends StatelessWidget {
  const QuranListRow({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.arabic,
    this.isFirst = false,
  });

  final int number;
  final String title;
  final String subtitle;
  final String? arabic;
  final VoidCallback onTap;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    // Transparent so the surrounding card's rounded corners show.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.listRowTall),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: isFirst
                ? null
                : const Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.numberTile,
                height: AppSizes.numberTile,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppSpacing.xs + 2),
                  ),
                ),
                child: AppText.label(
                  '$number'.withDigits(bangla: context.isBangla),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(title, weight: FontWeight.w700),
                    AppText.caption(subtitle, color: AppColors.inkMuted),
                  ],
                ),
              ),
              if (arabic != null) ...[
                const SizedBox(width: AppSpacing.xs),
                ExcludeSemantics(
                  child: AppArabicText(
                    arabic!,
                    fontSize: AppTextStyles.arabicNameSize,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "মক্কী · ৭ আয়াত"
String surahMeta(BuildContext context, SurahInfo s) {
  final l10n = context.l10n;
  return l10n.quranSurahMeta(
    s.isMeccan ? l10n.quranMeccan : l10n.quranMedinan,
    '${s.ayahCount}'.withDigits(bangla: context.isBangla),
  );
}
