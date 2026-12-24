import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/app_clipboard.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:flutter/material.dart';

/// One dua in full: title, when to say it, Arabic, pronunciation, meaning,
/// source, and a copy button.
class DuaCard extends StatelessWidget {
  const DuaCard({super.key, required this.dua, required this.onCopy});

  final Dua dua;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final when = dua.when;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: AppText.section(dua.title.of(bangla: bangla)),
                ),
              ),
              if (when != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: _Badge(when.of(bangla: bangla))),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppArabicText(
            dua.arabic,
            fontSize: AppTextStyles.arabicSize,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Labelled(
            label: l10n.duasPronunciation,
            text: dua.pronunciation.of(bangla: bangla),
          ),
          const SizedBox(height: AppSpacing.sm),
          _Labelled(
            label: l10n.duasMeaning,
            text: dua.meaning.of(bangla: bangla),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText.caption(
            l10n.duasSource(dua.source.of(bangla: bangla)),
            color: AppColors.inkMuted,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton.secondary(
            label: l10n.duasCopy,
            icon: Icons.copy_rounded,
            onPressed: onCopy,
          ),
        ],
      ),
    );
  }
}

/// Plain text for the clipboard, in the reader's language.
String duaCopyText(Dua dua, AppLocalizations l10n, {required bool bangla}) => [
  dua.title.of(bangla: bangla),
  dua.arabic,
  dua.pronunciation.of(bangla: bangla),
  dua.meaning.of(bangla: bangla),
  l10n.duasSource(dua.source.of(bangla: bangla)),
].join('\n\n');

/// Copies [dua] to the clipboard and says so.
Future<void> copyDua(BuildContext context, Dua dua) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final copied = await AppClipboard.copy(
    duaCopyText(dua, l10n, bangla: context.isBangla),
  );
  messenger.showMessage(copied ? l10n.duasCopied : l10n.errorGeneric);
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.caption(
          label,
          color: AppColors.inkMuted,
          weight: FontWeight.w700,
        ),
        const SizedBox(height: AppSpacing.xxs),
        AppText(text),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs / 2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadius.cardAll,
      ),
      child: AppText.caption(
        text,
        color: AppColors.accentText,
        weight: FontWeight.w600,
      ),
    );
  }
}
