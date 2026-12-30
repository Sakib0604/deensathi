import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/location/district_picker.dart';
import 'package:deensathi/core/widgets/location/locate_me_section.dart';
import 'package:deensathi/features/settings/presentation/controllers/location_picker_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Settings › Location: the same picker as onboarding, then save.
class LocationSettingsScreen extends ConsumerWidget {
  const LocationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(locationPickerControllerProvider);
    final controller = ref.read(locationPickerControllerProvider.notifier);
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final width = MediaQuery.sizeOf(context).width;
    final located = state.isFoundByLocation
        ? ref.watch(districtsProvider).byId(state.locatedDistrictId)
        : null;

    Future<void> save() async {
      final messenger = ScaffoldMessenger.of(context);
      final district = await controller.save();
      if (district == null || !context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.locationSaved(district.name(bangla: bangla))),
        ),
      );
      context.goBack();
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen(width),
                AppSpacing.md,
                AppSpacing.screen(width),
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIconButton.back(
                    semanticLabel: l10n.back,
                    onPressed: context.goBack,
                  ),
                  Expanded(
                    child: DistrictPicker(
                      districts: ref.watch(locationPickerDistrictsProvider),
                      selectedId: state.districtId,
                      onSearch: controller.search,
                      onChoose: controller.choose,
                      onNext: state.districtId == null ? null : save,
                      nextLabel: l10n.save,
                      locateMe: LocateMeSection(
                        isLocating: state.isLocating,
                        foundDistrictName: located?.name(bangla: bangla),
                        issue: state.issue,
                        onLocate: controller.useCurrentLocation,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
