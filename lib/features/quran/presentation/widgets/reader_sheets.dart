import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/presentation/controllers/quran_controllers.dart';
import 'package:deensathi/features/quran/presentation/widgets/footnote_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Footnotes of one ayah, loaded the first time they are opened.
Future<void> showFootnotes(
  BuildContext context, {
  required int surah,
  required int ayah,
  required TranslationInfo translation,
}) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the tab bar, not inside the tab.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, scroll) => Consumer(
        builder: (context, ref, _) {
          final l10n = context.l10n;
          return AsyncValueView(
            value: ref.watch(
              footnotesProvider((surah: surah, key: translation.key)),
            ),
            data: (notes) => ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                AppText.section(
                  '${l10n.quranFootnotes} · ${l10n.quranAyahNumber('$ayah'.withDigits(bangla: context.isBangla))}',
                ),
                AppText.caption(
                  '${translation.name} · ${translation.publisher}',
                  color: AppColors.inkMuted,
                ),
                const SizedBox(height: AppSpacing.sm),
                FootnoteText(notes[ayah - 1]),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// Text size and translation choice.
Future<void> showReaderSettings(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the tab bar, not inside the tab.
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final l10n = context.l10n;
        final prefs = ref.watch(quranPrefsProvider);
        final notifier = ref.read(quranPrefsProvider.notifier);
        final index = ref.watch(quranIndexProvider).value;
        final active = ref.watch(activeTranslationProvider).value;
        String n(String v) => v.withDigits(bangla: context.isBangla);
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            children: [
              AppText.section(l10n.quranTextSize),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: l10n.quranSmaller,
                      icon: Icons.text_decrease_rounded,
                      onPressed:
                          prefs.textScale > QuranPrefs.minTextScale + 0.01
                          ? () => notifier.changeTextScale(-1)
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton.secondary(
                      label: l10n.quranLarger,
                      icon: Icons.text_increase_rounded,
                      onPressed:
                          prefs.textScale < QuranPrefs.maxTextScale - 0.01
                          ? () => notifier.changeTextScale(1)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppText.section(l10n.quranChooseTranslation),
              const SizedBox(height: AppSpacing.xs),
              for (final t in index?.translations ?? const <TranslationInfo>[])
                ChoiceRow(
                  isSelected: t.key == active?.key,
                  onTap: () => notifier.setTranslation(t.key),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(t.name, weight: FontWeight.w600),
                      AppText.caption(
                        l10n.quranTranslationVersion(t.publisher, n(t.version)),
                        color: AppColors.inkMuted,
                      ),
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
