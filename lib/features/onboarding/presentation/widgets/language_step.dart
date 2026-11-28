import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/choice_row.dart';
import 'package:flutter/material.dart';

class LanguageStep extends StatelessWidget {
  const LanguageStep({
    super.key,
    required this.languageCode,
    required this.onChoose,
    required this.onNext,
  });

  final String languageCode;
  final ValueChanged<String> onChoose;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: AppSpacing.xl),
              const Center(child: _MoonTile()),
              const SizedBox(height: AppSpacing.sm),
              AppText.headline(l10n.welcomeGreeting, align: TextAlign.center),
              const SizedBox(height: AppSpacing.xxs),
              AppText(
                l10n.chooseLanguagePrompt,
                color: AppColors.inkMuted,
                align: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              _LanguageOption(
                letter: l10n.languageBanglaInitial,
                name: l10n.languageBangla,
                hint: l10n.languageBanglaHint,
                isSelected: languageCode == 'bn',
                onTap: () => onChoose('bn'),
              ),
              const SizedBox(height: AppSpacing.sm),
              _LanguageOption(
                letter: l10n.languageEnglishInitial,
                name: l10n.languageEnglish,
                hint: l10n.languageEnglishHint,
                isSelected: languageCode == 'en',
                onTap: () => onChoose('en'),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppText.caption(
                l10n.changeLaterInSettings,
                color: AppColors.inkMuted,
                align: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(label: l10n.getStarted, onPressed: onNext),
      ],
    );
  }
}

class _MoonTile extends StatelessWidget {
  const _MoonTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.heroIcon,
      height: AppSizes.heroIcon,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.xl)),
      ),
      child: const Icon(
        Icons.nightlight_round,
        size: AppSizes.heroIconGlyph,
        color: AppColors.accent,
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.letter,
    required this.name,
    required this.hint,
    required this.isSelected,
    required this.onTap,
  });

  final String letter;
  final String name;
  final String hint;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardAll,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardAll,
        child: ChoiceRow(
          isSelected: isSelected,
          onTap: onTap,
          minHeight: AppSizes.choiceRow,
          child: Row(
            children: [
              Container(
                width: AppSizes.rowIcon,
                height: AppSizes.rowIcon,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.surface : AppColors.primarySoft,
                  borderRadius: AppRadius.inputAll,
                ),
                child: ExcludeSemantics(
                  child: AppText.section(letter, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText.section(name),
                    AppText.caption(hint, color: AppColors.inkMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
