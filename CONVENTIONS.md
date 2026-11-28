# Coding conventions

These rules apply to every pull request. CI enforces formatting, lints and tests;
reviewers enforce the rest.

## 1. Architecture: feature-first, three layers

```
lib/
  app/                 startup, flavors, router, app shell
  core/                shared by every feature
    constants/         AppUrls
    error/             AppFailure, Result
    l10n/              Bangla and English text (ARB files)
    network/           ApiClient (the only HTTP code)
    platform/          interfaces for notifications, storage, compass, widgets
    theme/             AppColors, AppTextStyles, AppSpacing, AppRadius, AppTheme
    utils/             pure helpers (BanglaDigits, TimeFormat, clock)
    widgets/           AppText, AppButton, AppTextField, AppCard, AsyncValueView
  features/<feature>/
    domain/            entities + repository interfaces (plain Dart only)
    data/              repository implementations, data sources, DTOs, providers
    presentation/      controllers (Riverpod), screens, feature widgets
```

**The dependency rule.** `presentation → domain ← data`.

- `domain` imports nothing from Flutter, Firebase, Dio or other features.
- `presentation` never imports `data/repositories/...` implementations. It reads
  repositories only through providers.
- Widgets never call `ApiClient`, Firestore or plugins. Only repositories do.
- One feature does not import another feature's `data` or `presentation`.
  Shared things move to `core/`.

## 2. Logic and UI stay separate

- **Screens and widgets only display state and forward taps.** No calculations,
  no `DateTime` math, no `if` chains on business rules inside `build()`.
- **Business rules live in domain entities** (e.g. `PrayerSchedule.nextFastingEvent`)
  and are unit tested.
- **Screen logic lives in a controller**: `Notifier` / `AsyncNotifier`, named
  `<Screen>Controller`, with its provider `<screen>ControllerProvider`.
- Screens are `ConsumerWidget`. Use `ConsumerStatefulWidget` only for
  controllers of the Flutter kind (text, scroll, animation).
- Render async state with `AsyncValueView`, not hand-written loading/error code.

## 3. Reusable building blocks are mandatory

| Need | Use | Never |
|---|---|---|
| Text | `AppText.title(...)`, `AppText.caption(...)`, `AppArabicText` | `Text('...', style: TextStyle(fontSize: 18))` |
| Button | `AppButton`, `AppButton.secondary`, `AppButton.text`, `AppButton.danger`, `AppIconButton` | `ElevatedButton` styled by hand |
| Input | `AppTextField`, `AppTextField.search` | raw `TextField` with a custom decoration |
| Card | `AppCard(tone: ...)` | `Container` with border and radius copied around |
| Colour | `AppColors.primary` | `Color(0xFF...)` outside `app_colors.dart` |
| Font size/weight | `AppTextStyles.*` via `AppText` | numbers in widgets |
| Spacing | `AppSpacing.md`, `AppRadius.cardAll` | `EdgeInsets.all(13)` |
| URL | `AppUrls.privacyPolicy` | a URL string anywhere else |
| Route | `RoutePaths.quran` | `context.go('/quran')` |
| User-facing text | `context.l10n.someKey` (both ARB files) | hard-coded Bangla or English |

If a design needs something these don't cover, extend the shared widget or add a
variant. Don't fork a one-off copy.

## 4. Data and errors

- **All HTTP goes through `ApiClient`** (`get`, `post`, `put`, `patch`, `delete`,
  `download`). It returns `Result<T>`, never throws.
- **Repositories return `Result<T>`** for Firestore, HTTP and local data alike.
- **Every error becomes an `AppFailure`.** Users see a message chosen from its
  `type` (via l10n). `message` is for logs only.
- **JSON parsing lives in DTOs** in `data/` (`fromJson` / `toJson`). Domain
  entities don't know JSON exists.
- **Quran and translation text is never modified in code.** Display it with
  `AppArabicText` exactly as stored.

## 5. Naming

- Files and folders: `snake_case.dart`.
- Classes, enums, typedefs: `PascalCase`. Members and variables: `camelCase`.
- Providers end with `Provider`: `homeControllerProvider`.
- Private widgets used by one file start with `_`.
- Booleans read as questions: `isLoading`, `hasJoined`, `canEdit`.
- Repository interface `XRepository`; implementation names its source:
  `FirestoreGroupRepository`, `AdhanPrayerTimesRepository`.

## 6. Code style

- Run `dart format .` before every commit (CI fails on unformatted code).
- `flutter analyze` must be clean — infos included.
- Always package imports: `package:deensathi/...`.
- `const` wherever possible; trailing commas so the formatter keeps one
  argument per line.
- Keep files under ~250 lines and `build()` methods short: extract widgets.
- Comments explain *why*, not *what*. Mark planned work as `TODO(weekN):`.

## 7. Responsive and platform rules

- Layout changes by width (`AppBreakpoints`), never by `Platform.isAndroid`.
- Touch targets at least `AppSpacing.minTouchTarget` (48).
- Use minimum heights, not fixed heights, so 200% system text size still fits.
- Wrap screens in `SafeArea`; never hard-code a status bar height.
- Platform-specific code lives behind an interface in `core/platform/` with a
  conditional import (see `notification_service.dart`).

## 8. Tests

- Every domain rule and every controller has unit tests.
- Every repository has tests with a fake data source.
- Bug fix = a test that fails before the fix.

## 9. Git

- Branches: `feat/onboarding`, `fix/reminder-after-reboot`, `chore/ci-cache`.
- Commits: Conventional Commits — `feat: add district picker`, `fix: ...`.
- Branch from `dev`; open the pull request into `dev`. `main` only changes by
  merging `dev` for a release. One feature or fix per pull request, green CI.

### Pull request checklist

- [ ] No colour, font size, URL, route or user-facing string written inline
- [ ] New text added to **both** `app_bn.arb` and `app_en.arb`
- [ ] No logic in `build()`; rules in domain, screen logic in a controller
- [ ] Widgets don't touch `ApiClient`, Firestore or plugins directly
- [ ] Tested at 360 wide, on a tablet width, and at large text size
- [ ] Tests added or updated; `flutter analyze` and `flutter test` pass
