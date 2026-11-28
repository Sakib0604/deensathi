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

2. **Firebase (week 2).** `flutter pub add firebase_core`, then one options
   file per flavor:

   ```bash
   flutterfire configure --project=deen-sathi-staging --out=lib/firebase_options_staging.dart \
     --platforms=android,web --android-package-name=com.studio71.deensathi.staging
   flutterfire configure --project=deen-sathi --out=lib/firebase_options_prod.dart \
     --platforms=android,web --android-package-name=com.studio71.deensathi
   ```

   Move each `google-services.json` to `android/app/src/staging/` and
   `android/app/src/prod/`, pass the options into `bootstrap()`, and call
   `Firebase.initializeApp` there.
