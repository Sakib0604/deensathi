# দ্বীন সাথী · Deen Sathi

Bangla-first, ad-free, privacy-first Islamic companion app for Ramadan 2027.
Read [`CLAUDE.md`](CLAUDE.md) (project plan and decisions) and
[`CONVENTIONS.md`](CONVENTIONS.md) (coding rules) before changing anything.

## Run

```bash
flutter pub get
flutter run --flavor staging -t lib/main_staging.dart
flutter run -d chrome -t lib/main_staging.dart
```

Before every commit:

```bash
dart format lib test
flutter analyze --fatal-infos
flutter test
```

If a web build shows a blank page after adding a plugin package, the web
plugin registrant is stale: run `flutter clean` (or delete
`.dart_tool/flutter_build`) and build again.

## Try the admin panel on staging

[docs/staging-setup.md](docs/staging-setup.md)

## Branches

`main` (releases) ← `dev` (integration) ← `feat/…`, `fix/…`, `chore/…`.
Open pull requests into `dev`.

## Still to set up

1. **Fonts.** Download Hind Siliguri (Regular, Medium, SemiBold, Bold) and
   Amiri (Regular, Bold) from Google Fonts into `assets/fonts/`, then declare
   them under `flutter:` in `pubspec.yaml`:

   ```yaml
   fonts:
     - family: HindSiliguri
       fonts:
         - asset: assets/fonts/HindSiliguri-Regular.ttf
         - asset: assets/fonts/HindSiliguri-Medium.ttf
           weight: 500
         - asset: assets/fonts/HindSiliguri-SemiBold.ttf
           weight: 600
         - asset: assets/fonts/HindSiliguri-Bold.ttf
           weight: 700
     - family: Amiri
       fonts:
         - asset: assets/fonts/Amiri-Regular.ttf
         - asset: assets/fonts/Amiri-Bold.ttf
           weight: 700
   ```

## Firebase

Staging uses `deen-sathi-staging`, prod uses `deen-sathi-35833`. Options files
and `google-services.json` are committed (public IDs). To regenerate:

```bash
flutterfire configure --project=deen-sathi-staging --out=lib/firebase_options_staging.dart \
  --platforms=android,web --android-package-name=com.studio71.deensathi.staging \
  --android-out=android/app/src/staging/google-services.json
flutterfire configure --project=deen-sathi-35833 --out=lib/firebase_options_prod.dart \
  --platforms=android,web --android-package-name=com.studio71.deensathi \
  --android-out=android/app/src/prod/google-services.json
```

## Remote Config

All parameters, with defaults and descriptions, are in
`firebase/remoteconfig.template.json` (a test keeps it equal to the app's
built-in defaults). Publish it to a project — staging first — with:

```bash
firebase deploy --only remoteconfig --project deen-sathi-staging
```

This replaces that project's whole Remote Config template, so add conditions
(platform, percentage) in the console afterwards or in the file.
