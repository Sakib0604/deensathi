import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/language_step.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/locate_me_section.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/location_step.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:deensathi/features/onboarding/presentation/widgets/reminders_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First-run flow. When it finishes, the router redirects to Home.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.background,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OnboardingHeader(
                    current: state.stepNumber,
                    total: state.stepCount,
                    onBack: state.canGoBack ? controller.back : null,
                  ),
                  Expanded(child: _StepBody(state: state)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepBody extends ConsumerWidget {
  const _StepBody({required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(onboardingControllerProvider.notifier);
    return switch (state.step) {
      OnboardingStep.language => LanguageStep(
        languageCode: ref.watch(
          appSettingsProvider.select((s) => s.languageCode),
        ),
        onChoose: controller.chooseLanguage,
        onNext: controller.next,
      ),
      OnboardingStep.location => LocationStep(
        districts: ref.watch(onboardingDistrictsProvider),
        selectedId: state.districtId,
        onSearch: controller.search,
        onChoose: controller.chooseDistrict,
        onNext: state.canLeaveLocation && !state.isFinishing
            ? controller.next
            : null,
        locateMe: LocateMeSection(
          isLocating: state.isLocating,
          foundDistrictName: ref
              .watch(onboardingLocatedDistrictProvider)
              ?.name(bangla: context.isBangla),
          issue: state.locationIssue,
          onLocate: controller.useCurrentLocation,
        ),
      ),
      OnboardingStep.reminders => RemindersStep(
        isBusy: state.isFinishing,
        onEnable: controller.enableReminders,
        onSkip: controller.skipReminders,
      ),
    };
  }
}
