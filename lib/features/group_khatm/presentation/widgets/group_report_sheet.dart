import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:flutter/material.dart';

/// Why the user reports [name] (a member or the group). Null when they
/// closed the sheet without sending.
Future<ReportReason?> showReportSheet(BuildContext context, String name) =>
    showAppSheet<ReportReason>(
      context,
      title: context.l10n.groupReportTitle(name),
      builder: (_) => const _ReportForm(),
    );

class _ReportForm extends StatefulWidget {
  const _ReportForm();

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  ReportReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(l10n.groupReportBody, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final reason in ReportReason.values)
                ChoiceRow(
                  isSelected: _reason == reason,
                  onTap: () => setState(() => _reason = reason),
                  child: AppText(_label(l10n, reason)),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.groupReportSend,
          onPressed: _reason == null
              ? null
              : () => Navigator.of(context).pop(_reason),
        ),
      ],
    );
  }

  static String _label(AppLocalizations l10n, ReportReason reason) =>
      switch (reason) {
        ReportReason.name => l10n.groupReportName,
        ReportReason.behaviour => l10n.groupReportBehaviour,
        ReportReason.spam => l10n.groupReportSpam,
        ReportReason.other => l10n.groupReportOther,
      };
}
