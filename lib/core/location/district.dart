/// One of Bangladesh's 64 districts. [id] is a stable slug (`dhaka`,
/// `coxs-bazar`) used as the key for Remote Config offsets and FCM topics.
class District {
  const District({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.division,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String nameEn;
  final String nameBn;
  final String division;
  final double latitude;
  final double longitude;

  String name({required bool bangla}) => bangla ? nameBn : nameEn;

  /// Search match on either name, ignoring case and surrounding spaces.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameBn.contains(q) || nameEn.toLowerCase().contains(q);
  }
}

/// Domain rules over the district list.
extension DistrictList on List<District> {
  District? byId(String? id) {
    if (id == null) return null;
    for (final d in this) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Filtered by [query] and sorted by the name in the current language.
  List<District> search(String query, {required bool bangla}) {
    return where((d) => d.matches(query)).toList()..sort(
      (a, b) => a.name(bangla: bangla).compareTo(b.name(bangla: bangla)),
    );
  }
}
