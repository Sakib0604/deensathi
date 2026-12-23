import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter/material.dart';

/// One ayah: number, last-read marker, bookmark, Arabic, translation and a
/// footnotes button when the translation has footnote markers.
class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.ayah,
    required this.textScale,
    required this.showTranslation,
    required this.isLastRead,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onFootnotes,
    this.bismillah,
  });

  final Ayah ayah;
  final String? bismillah;
  final double textScale;
  final bool showTranslation;
  final bool isLastRead;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onFootnotes;

  /// `[১]`, `[2]` and the like mark a footnote in the translation.
  static final RegExp _marker = RegExp(r'\[[0-9০-৯]+\]');

  static bool hasFootnoteMarker(String? text) =>
      text != null && _marker.hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final translation = ayah.translation;
    final media = MediaQuery.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bismillah != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Center(
              child: AppArabicText(
                bismillah!,
                fontSize: AppTextStyles.arabicSize * textScale,
                color: AppColors.primary,
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardAll,
            border: Border.all(
              color: isLastRead ? AppColors.accent : AppColors.outline,
              width: isLastRead ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    label: l10n.quranAyahNumber('${ayah.number}'),
                    excludeSemantics: true,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: AppSizes.numberTile - 6,
                        minHeight: AppSizes.numberTile - 6,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(
                          AppSizes.numberTile,
                        ),
                      ),
                      child: AppText.label(
                        '${ayah.number}'.withDigits(bangla: bangla),
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (ayah.isSajda) ...[
                    const SizedBox(width: AppSpacing.xs),
                    AppText.caption(
                      l10n.quranSajda,
                      color: AppColors.accentText,
                    ),
                  ],
                  const Spacer(),
                  if (isLastRead)
                    AppText.caption(
                      l10n.quranLastReadMarker,
                      color: AppColors.accentText,
                      weight: FontWeight.w600,
                    ),
                  AppIconButton(
                    icon: isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    semanticLabel: isBookmarked
                        ? l10n.quranBookmarkRemove
                        : l10n.quranBookmarkAdd,
                    onPressed: onBookmark,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: AppArabicText(
                  ayah.arabic,
                  fontSize: AppTextStyles.arabicSize * textScale,
                ),
              ),
              if (showTranslation && translation != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: MediaQuery(
                    data: media.copyWith(
                      textScaler: TextScaler.linear(
                        media.textScaler.scale(1) * textScale,
                      ),
                    ),
                    child: AppText(translation, color: AppColors.inkMuted),
                  ),
                ),
                if (hasFootnoteMarker(translation))
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppButton.text(
                      label: l10n.quranFootnotes,
                      icon: Icons.notes_rounded,
                      onPressed: onFootnotes,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
