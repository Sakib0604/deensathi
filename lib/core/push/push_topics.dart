/// The FCM topics this app uses. No district topic: subscribing would tell
/// the server where the user is.
abstract final class PushTopics {
  static const String bangladesh = 'bd';
  static const String bangla = 'lang-bn';
  static const String english = 'lang-en';
  static const Set<String> all = {bangladesh, bangla, english};

  /// Topics this phone should be on. Empty until onboarding is finished, so
  /// a phone that never got past it is never registered.
  static Set<String> wanted({
    required bool hasOnboarded,
    required bool isInBangladesh,
    required String languageCode,
  }) => {
    if (hasOnboarded) ...{
      if (isInBangladesh) bangladesh,
      languageCode == 'bn' ? bangla : english,
    },
  };
}
