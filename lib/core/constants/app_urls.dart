/// The ONLY file where URLs are written.
/// Widgets, controllers and repositories refer to these names.
abstract final class AppUrls {
  // ── API base URLs (per flavor) ─────────────────────────────────────────
  // The Spring Boot server arrives after Eid; until then these stay unused.
  static const String stagingApiBase = 'https://api-staging.example.com';
  static const String prodApiBase = 'https://api.example.com';

  // ── API endpoints (relative to the base URL) ──────────────────────────
  // Add endpoints here as the server gains them, e.g.:
  // static const String groups = '/v1/groups';
  // static String group(String id) => '/v1/groups/$id';

  // ── External links ────────────────────────────────────────────────────
  static const String tanzil = 'https://tanzil.net';
  static const String quranEnc = 'https://quranenc.com';
  static const String privacyPolicy =
      'https://deen-sathi-35833.web.app/privacy';
  static const String accountDeletion =
      'https://deen-sathi-35833.web.app/delete-account';
  static const String playStore =
      'https://play.google.com/store/apps/details?id=com.studio71.deensathi';

  // ── Admin panel ───────────────────────────────────────────────────────
  /// Where the owner starts the publishing job by hand ("Run workflow").
  static const String publishWorkflow =
      'https://github.com/Sakib0604/deensathi/actions/workflows/'
      'publish-config.yml';

  /// The same for the message job.
  static const String pushWorkflow =
      'https://github.com/Sakib0604/deensathi/actions/workflows/'
      'send-push.yml';

  // ── Invite links ──────────────────────────────────────────────────────
  // The Android manifest opens these hosts in the app (build.gradle.kts).
  static const String stagingWebBase = 'https://deen-sathi-staging.web.app';
  static const String prodWebBase = 'https://deen-sathi-35833.web.app';
  static String groupInvite(String webBase, String code) =>
      '$webBase/join/$code';
}
