/// Choices the user makes on this device. Never leaves the phone.
class AppSettings {
  const AppSettings({
    this.languageCode = defaultLanguageCode,
    this.districtId,
    this.remindersEnabled = false,
    this.hasOnboarded = false,
  });

  static const String defaultLanguageCode = 'bn';
  static const List<String> languageCodes = ['bn', 'en'];

  final String languageCode;
  final String? districtId;
  final bool remindersEnabled;
  final bool hasOnboarded;

  AppSettings copyWith({
    String? languageCode,
    String? districtId,
    bool? remindersEnabled,
    bool? hasOnboarded,
  }) => AppSettings(
    languageCode: languageCode ?? this.languageCode,
    districtId: districtId ?? this.districtId,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    hasOnboarded: hasOnboarded ?? this.hasOnboarded,
  );
}
