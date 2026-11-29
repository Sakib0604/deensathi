import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OnboardingStep { language, location, reminders }

/// Why "use current location" didn't pick a district.
enum LocationIssue {
  permissionDenied,
  serviceDisabled,
  outsideBangladesh,
  failed,
}

class OnboardingState {
  const OnboardingState({
    required this.steps,
    this.step = OnboardingStep.language,
    this.query = '',
    this.districtId,
    this.isFinishing = false,
    this.isLocating = false,
    this.locatedDistrictId,
    this.locationIssue,
  });

  /// Steps shown on this platform (no reminders step on web).
  final List<OnboardingStep> steps;
  final OnboardingStep step;
  final String query;
  final String? districtId;
  final bool isFinishing;
  final bool isLocating;

  /// Set when GPS found the district (shown as a confirmation).
  final String? locatedDistrictId;
  final LocationIssue? locationIssue;

  int get stepNumber => steps.indexOf(step) + 1;
  int get stepCount => steps.length;
  bool get canGoBack => stepNumber > 1;
  bool get canLeaveLocation => districtId != null;

  /// GPS found the district that is still selected.
  bool get isSelectedFromLocation =>
      locatedDistrictId != null && locatedDistrictId == districtId;

  OnboardingState copyWith({
    OnboardingStep? step,
    String? query,
    String? districtId,
    bool? isFinishing,
    bool? isLocating,
  }) => OnboardingState(
    steps: steps,
    step: step ?? this.step,
    query: query ?? this.query,
    districtId: districtId ?? this.districtId,
    isFinishing: isFinishing ?? this.isFinishing,
    isLocating: isLocating ?? this.isLocating,
    locatedDistrictId: locatedDistrictId,
    locationIssue: locationIssue,
  );

  /// The outcome of a GPS attempt replaces the previous one.
  OnboardingState withLocationResult({
    String? districtId,
    LocationIssue? issue,
  }) => OnboardingState(
    steps: steps,
    step: step,
    query: query,
    districtId: districtId ?? this.districtId,
    isFinishing: isFinishing,
    locatedDistrictId: districtId,
    locationIssue: issue,
  );
}

/// Language → location → reminders. Language and district are saved as soon
/// as they are confirmed; finishing marks onboarding done, and the router
/// then moves to Home.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final remindersSupported = ref
        .read(notificationServiceProvider)
        .isSupported;
    return OnboardingState(
      steps: [
        OnboardingStep.language,
        OnboardingStep.location,
        if (remindersSupported) OnboardingStep.reminders,
      ],
      districtId: ref.read(appSettingsProvider).districtId,
    );
  }

  Future<void> chooseLanguage(String code) =>
      ref.read(appSettingsProvider.notifier).setLanguage(code);

  void search(String query) => state = state.copyWith(query: query);

  void chooseDistrict(String id) => state = state.copyWith(districtId: id);

  /// GPS → nearest district. Leaves the manual list as the fallback.
  Future<void> useCurrentLocation() async {
    if (state.isLocating) return;
    state = state.copyWith(isLocating: true);
    final result = await ref
        .read(deviceLocationServiceProvider)
        .currentPosition();
    state = result.fold(
      onOk: (point) {
        final district = ref.read(districtsProvider).nearestTo(point);
        return district == null
            ? state.withLocationResult(issue: LocationIssue.outsideBangladesh)
            : state.withLocationResult(districtId: district.id);
      },
      onErr: (failure) => state.withLocationResult(
        issue: switch (failure.type) {
          FailureType.locationPermissionDenied =>
            LocationIssue.permissionDenied,
          FailureType.locationServiceDisabled => LocationIssue.serviceDisabled,
          _ => LocationIssue.failed,
        },
      ),
    );
  }

  void next() {
    if (state.step == OnboardingStep.location) {
      confirmLocation();
      return;
    }
    _goTo(state.stepNumber); // index of the following step
  }

  void back() {
    if (state.canGoBack) _goTo(state.stepNumber - 2);
  }

  Future<void> confirmLocation() async {
    final id = state.districtId;
    if (id == null) return;
    await ref.read(appSettingsProvider.notifier).setDistrict(id);
    if (state.steps.contains(OnboardingStep.reminders)) {
      state = state.copyWith(step: OnboardingStep.reminders);
    } else {
      await _finish(remindersEnabled: false);
    }
  }

  Future<void> enableReminders() async {
    state = state.copyWith(isFinishing: true);
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    await _finish(remindersEnabled: granted);
  }

  Future<void> skipReminders() => _finish(remindersEnabled: false);

  void _goTo(int index) {
    if (index < 0 || index >= state.steps.length) return;
    state = state.copyWith(step: state.steps[index]);
  }

  Future<void> _finish({required bool remindersEnabled}) async {
    state = state.copyWith(isFinishing: true);
    await ref
        .read(appSettingsProvider.notifier)
        .completeOnboarding(remindersEnabled: remindersEnabled);
  }
}

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

/// Districts matching the search, sorted by name in the app's language.
final onboardingDistrictsProvider = Provider.autoDispose<List<District>>((ref) {
  final query = ref.watch(onboardingControllerProvider.select((s) => s.query));
  final bangla = ref.watch(
    appSettingsProvider.select((s) => s.languageCode == 'bn'),
  );
  return ref.watch(districtsProvider).search(query, bangla: bangla);
});

/// The district GPS found, while it is still the selection.
final onboardingLocatedDistrictProvider = Provider.autoDispose<District?>((
  ref,
) {
  final state = ref.watch(onboardingControllerProvider);
  if (!state.isSelectedFromLocation) return null;
  return ref.watch(districtsProvider).byId(state.locatedDistrictId);
});
