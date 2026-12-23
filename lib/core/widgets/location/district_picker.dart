import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:flutter/material.dart';

/// District search list with the "use current location" block on top.
/// Used by onboarding and by Settings › Location.
class DistrictPicker extends StatelessWidget {
  const DistrictPicker({
    super.key,
    required this.districts,
    required this.selectedId,
    required this.onSearch,
    required this.onChoose,
    required this.onNext,
    required this.locateMe,
    this.nextLabel,
  });

  /// Label of the bottom button (default "Next").
  final String? nextLabel;

  /// The "use current location" block shown above the search field.
  final Widget locateMe;
  final List<District> districts;
  final String? selectedId;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onChoose;

  /// Null while no district is chosen (the button is then disabled).
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        AppText.headline(l10n.chooseAreaTitle),
        const SizedBox(height: AppSpacing.xxs),
        AppText(l10n.chooseAreaBody, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.lg),
        locateMe,
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.districtSearchLabel,
          hint: l10n.districtSearchHint,
          prefixIcon: Icons.search_rounded,
          textInputAction: TextInputAction.search,
          onChanged: onSearch,
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: _DistrictList(
            districts: districts,
            selectedId: selectedId,
            onChoose: onChoose,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.shield_outlined,
              size: AppSpacing.lg,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppText.caption(
                l10n.locationPrivacy,
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(label: nextLabel ?? l10n.next, onPressed: onNext),
      ],
    );
  }
}

class _DistrictList extends StatelessWidget {
  const _DistrictList({
    required this.districts,
    required this.selectedId,
    required this.onChoose,
  });

  final List<District> districts;
  final String? selectedId;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    if (districts.isEmpty) {
      return Center(
        child: AppText(context.l10n.noDistrictFound, color: AppColors.inkMuted),
      );
    }
    final bangla = context.isBangla;
    // Shrink to the rows when a search leaves only a few; scroll when long.
    return Align(
      alignment: Alignment.topCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardAll,
          border: Border.all(color: AppColors.outline),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.cardAll,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: districts.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (context, i) {
              final district = districts[i];
              final isSelected = district.id == selectedId;
              return ChoiceRow(
                isSelected: isSelected,
                onTap: () => onChoose(district.id),
                child: AppText(
                  district.name(bangla: bangla),
                  weight: isSelected ? FontWeight.w600 : null,
                  color: isSelected ? AppColors.primary : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
