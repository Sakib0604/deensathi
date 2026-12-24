/// Choices the user makes on this device. The settings themselves never leave
/// the phone.
class AppSettings {
  const AppSettings({
    this.languageCode = defaultLanguageCode,
    this.districtId,
    this.remindersEnabled = false,
    this.hasOnboarded = false,
    this.crashReports = true,
  });

  static const String defaultLanguageCode = 'bn';
  static const List<String> languageCodes = ['bn', 'en'];

  final String languageCode;
  final String? districtId;
  final bool remindersEnabled;
  final bool hasOnboarded;

  /// Whether crash reports may be sent (on until the user turns it off).
  final bool crashReports;

  AppSettings copyWith({
    String? languageCode,
    String? districtId,
    bool? remindersEnabled,
    bool? hasOnboarded,
    bool? crashReports,
  }) => AppSettings(
    languageCode: languageCode ?? this.languageCode,
    districtId: districtId ?? this.districtId,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    hasOnboarded: hasOnboarded ?? this.hasOnboarded,
    crashReports: crashReports ?? this.crashReports,
  );
}
