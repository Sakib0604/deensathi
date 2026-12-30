import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_issue.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationPickerState {
  const LocationPickerState({
    this.query = '',
    this.districtId,
    this.isLocating = false,
    this.locatedDistrictId,
    this.issue,
  });

  final String query;
  final String? districtId;
  final bool isLocating;
  final String? locatedDistrictId;
  final LocationIssue? issue;

  bool get isFoundByLocation =>
      locatedDistrictId != null && locatedDistrictId == districtId;
}

/// Settings › Location: pick a district by search or GPS, then save.
class LocationPickerController extends Notifier<LocationPickerState> {
  @override
  LocationPickerState build() =>
      LocationPickerState(districtId: ref.read(appSettingsProvider).districtId);

  void search(String query) => state = LocationPickerState(
    query: query,
    districtId: state.districtId,
    locatedDistrictId: state.locatedDistrictId,
    issue: state.issue,
  );

  void choose(String id) => state = LocationPickerState(
    query: state.query,
    districtId: id,
    locatedDistrictId: state.locatedDistrictId,
  );

  Future<void> useCurrentLocation() async {
    if (state.isLocating) return;
    state = LocationPickerState(
      query: state.query,
      districtId: state.districtId,
      isLocating: true,
    );
    final result = await ref
        .read(deviceLocationServiceProvider)
        .currentPosition();
    state = result.fold(
      onOk: (point) {
        final district = ref.read(districtsProvider).nearestTo(point);
        return district == null
            ? LocationPickerState(
                query: state.query,
                districtId: state.districtId,
                issue: LocationIssue.outsideBangladesh,
              )
            : LocationPickerState(
                query: state.query,
                districtId: district.id,
                locatedDistrictId: district.id,
              );
      },
      onErr: (failure) => LocationPickerState(
        query: state.query,
        districtId: state.districtId,
        issue: LocationIssue.fromFailure(failure.type),
      ),
    );
  }

  /// Saves the choice; returns the district, or null if nothing is chosen.
  Future<District?> save() async {
    final id = state.districtId;
    if (id == null) return null;
    await ref.read(appSettingsProvider.notifier).setDistrict(id);
    return ref.read(districtsProvider).byId(id);
  }
}

final locationPickerControllerProvider =
    NotifierProvider.autoDispose<LocationPickerController, LocationPickerState>(
      LocationPickerController.new,
    );

final locationPickerDistrictsProvider = Provider.autoDispose<List<District>>((
  ref,
) {
  final query = ref.watch(
    locationPickerControllerProvider.select((s) => s.query),
  );
  final bangla = ref.watch(
    appSettingsProvider.select((s) => s.languageCode == 'bn'),
  );
  return ref.watch(districtsProvider).search(query, bangla: bangla);
});
