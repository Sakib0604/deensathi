import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OnboardingStep { language, location, reminders }

class OnboardingState {
  const OnboardingState({
    required this.steps,
    this.step = OnboardingStep.language,
    this.query = '',
    this.districtId,
    this.isFinishing = false,
  });

  /// Steps shown on this platform (no reminders step on web).
  final List<OnboardingStep> steps;
  final OnboardingStep step;
  final String query;
  final String? districtId;
  final bool isFinishing;

  int get stepNumber => steps.indexOf(step) + 1;
  int get stepCount => steps.length;
  bool get canGoBack => stepNumber > 1;
  bool get canLeaveLocation => districtId != null;

  OnboardingState copyWith({
    OnboardingStep? step,
    String? query,
    String? districtId,
    bool? isFinishing,
  }) => OnboardingState(
    steps: steps,
    step: step ?? this.step,
    query: query ?? this.query,
    districtId: districtId ?? this.districtId,
    isFinishing: isFinishing ?? this.isFinishing,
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
