# CLAUDE.md — Deen Sathi (দ্বীন সাথী)

This file is the single source of truth for this project. Read it fully, then
`CONVENTIONS.md`, before changing anything. When a decision here changes, update
this file in the same pull request and add a line to the Decision log at the end.

---

## 1. The product

- **Name:** দ্বীন সাথী · Deen Sathi ("companion in faith")
- **What:** a Bangla-first, ad-free, privacy-first Islamic companion app, launched
  for **Ramadan 2027** and useful all year.
- **Who:** Bangladesh first (~91% Android), plus the Bangla-speaking diaspora.
  English is the second language.
- **Positioning:** the local "district timetable" apps are cluttered and
  ad-heavy; the global leaders aren't Bangla-first. Deen Sathi wins on quality,
  trust, privacy and one unique feature: **Group Khatm** (a family or friends
  split the 30 juz together).
- **Owner/developer:** one engineer, 8 hours a day, 5 days a week (weekends are
  reserve). Former Flutter developer.

### Fixed identifiers (never change these)

| Thing | Value |
|---|---|
| Android application ID / iOS bundle ID | `com.studio71.deensathi` |
| Staging application ID | `com.studio71.deensathi.staging` |
| Dart package | `deensathi` (imports: `package:deensathi/...`) |
| Firebase projects | staging `deen-sathi-staging`, prod `deen-sathi-35833` (display name "Deen Sathi") |
| Public web address | `https://deen-sathi-35833.web.app` (follows the prod project ID; custom domain after Eid; `AppUrls`) |
| Play Store title (≤30 chars) | `Deen Sathi: সেহরি ইফতার নামাজ` |

### Key dates

| Date | Milestone |
|---|---|
| Nov 30, 2026 | Development starts |
| Dec 18 | Closed test starts (Google Play needs 12+ testers for 14 days; aim for 15–20) |
| Jan 2, 2027 | Apply for Play production access |
| ~Jan 6 | v1 live on Google Play |
| ~Jan 13 | v1.1: Group Khatm switched on |
| ~Jan 20 | v1.2: tracker sync |
| ~Jan 28 | PWA Lite launches |
| **Feb 1** | **Feature freeze.** After this: fixes and config only. |
| Feb 8 or 9 | Ramadan starts (Gulf forecasts Feb 8; Bangladesh usually one day later — follow the Islamic Foundation's expected date) |

Store accounts (Play Console, App Store) are handled by the owner, not by you.

---

## 2. Scope

### v1 — offline core (works with no internet, no account)

- Onboarding: language → location (GPS or district) → reminder permission
- Prayer times + live Sehri/Iftar countdown, 30-day Ramadan timetable
- Reminders: Sehri, Iftar, five prayers (Android/iOS only, scheduled on device)
- Hijri date with a remote day offset (moon sighting)
- Quran reader: Arabic + Bangla + English, surah/para lists, last read, bookmarks, footnotes
- Khatm planner (pages per day, recalculates when behind)
- Ramadan tracker (fast, 5 prayers, taraweeh, Quran pages) — on device
- Duas (with Arabic, Bangla pronunciation, meaning, source), tasbih, Qibla
- Last 10 nights mode (automatic from 21 Ramadan), Android home-screen widget
- Settings, Prayer-time settings, Sources/About screen

### v2 — online features (shipped as updates, each behind a feature switch)

- Group Khatm (Firestore), report and block
- Optional sign-in (anonymous → Google; Sign in with Apple on iOS) and tracker sync
- Account deletion (in app + web page) — required by the stores once accounts exist

### Admin panel (Flutter Web, for the owner and helpers)

Prayer times control, feature switches, moderation, push notifications,
users, audit log.

### PWA Lite (same Flutter codebase, web build)

Everything except: reminders (none on web), home-screen widget (none), live
compass (shows a bearing card instead). Shows an "Get the Android app for
reminders" banner on Android browsers and an install guide on iPhone.

### Explicitly NOT before Eid

iOS release, Quran audio and tafsir, an always-on Spring Boot server, custom
domain, dark mode, admin dashboard and content modules, web push reminders,
mosque/community groups, recurring monthly khatm.

---

## 3. Stack and costs ($0 except the $25 Play fee)

| Layer | Choice |
|---|---|
| App | Flutter (Android, web now; iOS later from the same code) |
| State | Riverpod (`Notifier`/`AsyncNotifier`, no code generation) |
| Routing | go_router with `StatefulShellRoute` (5 tabs), path URLs on web |
| HTTP | dio, wrapped by `ApiClient` (only used once a server exists) |
| Local DB | Quran: bundled split JSON (no DB); drift (SQLite) when app data needs it; `shared_preferences` for settings |
| Prayer times | `adhan_dart` (offline calculation) |
| Notifications | `flutter_local_notifications` + `timezone` |
| Qibla / widget | `flutter_qiblah`, `home_widget` |
| Backend | **Firebase Spark plan (free, no card)**: Auth, Firestore, Remote Config, FCM, Crashlytics, App Check, Hosting |
| Scheduled jobs | **Spring Boot command-line jobs run by GitHub Actions** (no always-on server) |
| Admin panel | Flutter Web on Firebase Hosting |
| PWA hosting | GitHub Pages or Cloudflare Pages (Firebase Hosting free transfer is only 360 MB/day) |
| CI/CD | GitHub Actions (+ Codemagic later for iOS builds) |

**Never** add a paid service, upgrade Firebase to Blaze, or add a package that
needs either. If something seems to need it, stop and ask.

Spark limits to design around: Firestore **50,000 reads and 20,000 writes per
day**. Exceeding them makes requests fail until the daily reset (around 2 PM
Bangladesh time); it never bills. The offline core uses zero reads.

---

## 4. Architecture

Feature-first, three layers. Full rules in `CONVENTIONS.md`.

```
lib/
  app/              config (flavors), router, app shell
  core/             constants (AppUrls), error (AppFailure, Result), l10n,
                    network (ApiClient), platform (interfaces), theme, utils, widgets
  features/<name>/
    domain/         entities + repository interfaces (plain Dart only)
    data/           repository implementations, data sources, DTOs, providers
    presentation/   controllers, screens, feature widgets
```

- Dependency rule: `presentation → domain ← data`. Widgets never touch
  `ApiClient`, Firestore or plugins.
- Repositories return `Result<T>` (`Ok`/`Err`) and never throw. Errors become
  `AppFailure`; users see an l10n message chosen from its type.
- Shared widgets are mandatory: `AppText`, `AppArabicText`, `AppButton`,
  `AppIconButton`, `AppTextField`, `AppCard`, `AsyncValueView`.
- No colour, font size, spacing, URL, route or user-facing string written
  inline. Use `AppColors`, `AppTextStyles`, `AppSpacing`/`AppRadius`, `AppUrls`,
  `RoutePaths`, and both ARB files (`app_bn.arb`, `app_en.arb`).
- Platform-specific code sits behind interfaces in `core/platform/` with a
  conditional import (mobile vs web), e.g. `NotificationService`.
- Flavors: `staging` and `prod`, entry points `lib/main_staging.dart` and
  `lib/main_prod.dart`, each with its own Firebase options file.

### Current state of the repo

The Day 1 skeleton from the starter: theme, shared widgets, `ApiClient`, l10n,
responsive 5-tab shell, `NotificationService` interface (stubs), Android
`staging`/`prod` flavors, and a Home screen whose countdown and prayer list come
from `AdhanPrayerTimesRepository` (Karachi, Hanafi, Sehri = Fajr, Iftar =
Maghrib, per-prayer minute adjustments). First launch shows onboarding
(language → district → reminders; no reminders step on web); the chosen
district (default Dhaka) drives prayer times; "use current location" (GPS,
coarse only) picks the nearest district, or explains why it couldn't.
Adjustments are zero until Remote Config offsets arrive (week 2).

Home shows the Hijri date, civil date, district, a live countdown (Ramadan:
Sehri/Iftar, rolling to tomorrow's Sehri after Iftar; otherwise the next
prayer) and today's prayers; "Full timetable" opens the 30-day Ramadan
timetable (`/timetable`, three ashra tabs). Dates come from `core/calendar/`:
tabular Hijri calendar + a day offset (built-in default −1 for Bangladesh),
and the Ramadan start is derived from it (1448 → 9 Feb 2027).

Remote Config is connected: `core/config/` — `AppFlags` (validated values with
safe built-in defaults), `FeatureFlags` (the only reader; live updates), and
the Firebase source started in `bootstrap()` (fetch in the background; 1 min
interval on staging, 1 h on prod). It drives `hijri_offset_bd`,
`ramadan_start_bd` (accepted only within 3 days of the calculated start) and
`district_offsets` (±5 min). `firebase/remoteconfig.template.json` holds every
parameter; a test keeps it equal to the app's defaults.

Home layouts (`HomeLayout`, by window size only): compact on short phones
(<700 high), one column on phones, two columns from 600 wide (wider when the
system text is larger) up to 1160. The navigation rail becomes a 240-wide
labelled sidebar from 1200. On phones the date and countdown stay in place
while the rest scrolls (not with large text or in a very low window).

Last 10 nights mode (switch `feature_last10_nights`): from Maghrib on the 20th
fast to Fajr on the 30th, Home shows a gold card with tonight's number
(21–30), the odd nights and a button to the Laylatul Qadr dua (`/duas/:id`).
The rule is `LastTenNights` in `core/calendar/`.

Back buttons use `context.goBack()` (`app/router/back_navigation.dart`), which
goes Home when nothing is behind the screen (deep link, browser refresh).

More tab: tiles follow the feature switches (Zakat shows
"শীঘ্রই" until built). Settings (`/settings`): location (`/settings/location`,
the shared district picker with GPS; the Home district chip opens it),
calculation (`/settings/prayer`: Karachi / MWL / Umm al-Qura / ISNA, Asr
madhab, hand adjustments ±10 min for Fajr/Maghrib/Isha that add to the
Remote Config district calibration), language. Sources (`/sources`): Tanzil,
both Bangla translations and Saheeh with versions read from the bundled
data, adhan_dart and district-data credits, privacy policy URL, Flutter's
licence page. Links open in the browser through `LinkOpener`
(`core/platform/links/`, url_launcher; https only).

Quran (tab `/quran`, reader `/quran/:surah?ayah=N`): surah / para /
bookmark lists with search, a "continue reading" card, and a reader that
builds only visible ayahs outward from the opening ayah, saves the top ayah
as last read when scrolling stops, toggles translation, changes text size,
switches between the three translations, and opens footnotes on demand
(`<b>` rendered as bold, text otherwise untouched). Reading prefs live in
shared_preferences. 

Khatm planner (`/khatm`, card on Home, switch `feature_khatm_planner`): one
khatm per Ramadan; today's target = ceil(pages left ÷ days left), so missed or
extra reading spreads over the remaining days (day 1 = 21 pages). The log is
pages per calendar date in shared_preferences, on the device only. Juz start
pages are a constant in `features/khatm/domain/quran_pages.dart` until the
Quran build script provides Tanzil metadata. Switched-off features open
`FeatureOffView` ("এই ফিচার এখন বন্ধ আছে"). "Continue" opens the reader at
the next page through `/quran/page/:page`, which resolves a mushaf page to its
first ayah.

Ramadan tracker (tab `/tracker`, switch `feature_tracker`): fast, five
prayers, taraweeh and Quran reading as a daily checklist; a strip of the 30
Ramadan days (days after today can't be chosen), progress for the chosen day
and a fasting streak. Ticks are stored per calendar date in
shared_preferences (`tracker.log`), on the device only. Before Ramadan the
tab says when it starts.

Duas (tab `/duas`, switch `feature_duas`): four sections (Ramadan,
morning-evening, prayer, daily); the chosen dua in full (title, when to say
it, Arabic, pronunciation, meaning, source, copy button) and the section's
other duas below it. Content: `assets/data/duas.json` (16 duas, Bangla and
English for every field) with `"reviewed": false` — **it must be reviewed by
a knowledgeable person before release**, then set to true. No audio (after
Eid); copy instead of share until a share package is approved.

Tasbih (`/tasbih`, from More; switch `feature_tasbih`): Subhanallah /
Alhamdulillah / Allahu Akbar, tap anywhere around the ring to count (light
haptic), 33 per dhikr then "সম্পন্ন" (counting continues), reset per dhikr,
and today's total (starts again each day). Stored in shared_preferences
(`tasbih.state`), on the device only.

Qibla (`/qibla`, from More; switch `feature_qibla`): great-circle bearing
from the chosen district to the Kaaba (`features/qibla/domain/qibla.dart`,
checked against London/New York/Dhaka reference values), compass dial with
the Kaaba on the rim, angle, 8-point direction and distance. The heading
comes from `CompassService` (`core/platform/compass/`): on Android/iOS
flutter_qiblah's sensor check + its compass stream (heading only — the
bearing never needs GPS), behind a `dart.library.io` conditional import
because the package uses `dart:io`; on the web and devices without a
magnetometer `NoCompassService`, so north stays at the top and the card
explains how to turn. With a heading the dial turns, and a pill says
"facing the Qibla" (±5°) or which way to turn.

Reminders (Android/iOS only): `ReminderPlanner`
(`features/prayer_times/domain/entities/reminder_plan.dart`) turns the next
10 days of schedules into notifications — Sehri 30 min before it ends and
Iftar 10 min before (fasting days only), and optionally each of the five
prayers at its start. `reminderSyncProvider` (watched by the app root)
replaces everything on the device whenever the plan, district or language
changes, worded in the app language; at most 300 on Android and 60 on iOS.
`MobileNotificationService` uses flutter_local_notifications with UTC
`TZDateTime`s (absolute moments, no time-zone database), two channels
(Sehri & Iftar high, prayers default), exact alarms when the user allows
them (inexact otherwise), and the plugin's boot receiver to survive
reboots. Settings › রিমাইন্ডার: three switches (turning one on asks for
permission first), an exact-alarm notice with "Allow", and an Android
battery-saver help screen (`/settings/battery`). Not yet tried on a real
phone.

Android home-screen widgets (switch `feature_widget`): 2×2 countdown, 4×2
countdown + today's five prayers, 4×1 next prayer + Iftar. `WidgetTimeline`
(`features/prayer_times/domain/entities/widget_timeline.dart`) works out every
change for the next 30 days (each prayer, Sehri end, Iftar, midnight; the same
countdown rule as Home); `homeWidgetSyncProvider` (watched by the app root)
words them in the app language and sends them as JSON through
`HomeWidgetService` (`core/platform/home_widget/`, home_widget package, Android
only). The Kotlin side (`android/.../widget/`) holds no prayer rule: it shows
the step for now, counts down with a `Chronometer`, and sets its own alarm to
refresh when the step ends (exact if the user allowed exact alarms, otherwise
within 10 minutes; home_widget's scheduler can be an hour late then). After 30 days without opening the
app it asks to open it. The countdown digits follow the phone's language, not
the app's (a `Chronometer` limit); all other text follows the app.
Widget colours are repeated in `res/values/colors.xml`.

Crash reports (Crashlytics, Android/iOS): `CrashReporter`
(`core/platform/crash/`); `installCrashHandlers` in `bootstrap()` sends every
uncaught error, `crashReportingSyncProvider` follows Settings › গোপনীয়তা
(on by default; off also deletes unsent reports). Never attach a name,
district, tracker or reading data. Prod debug builds never send. Before
obfuscated releases, upload the Dart symbols (`firebase
crashlytics:symbols:upload`).

Push messages (FCM, Android only): `PushService` (`core/platform/push/`).
Nothing is registered until onboarding is finished; then `pushSyncProvider`
(`core/push/`) puts the phone on `bd` + its language topic at every launch.
Android shows messages itself while the app is closed (channel
`announcements`, set in the manifest); while it is open the app shows them
through `NotificationService`. A `route` key in the message data (e.g.
`/timetable`) opens that screen on tap; anything that isn't a screen of this
app is ignored (`app/router/push_opener.dart`).

Group Khatm (built; on in staging, off in prod; switch
`feature_group_khatm`): `/groups` (list, from More and the Khatm
planner), `/groups/new`, `/groups/join` (paste a code), `/groups/:id` (progress,
30-juz grid, my juz, members, invite code, owner's menu) and
`/groups/:id/settings` (the new-group form again). Looking around creates no
account: the name sheet (`ensureGroupProfile`) appears on the first create or
join and signs in then. `groupProvider` is one live group; `GroupActions`
(widgets) runs sheet → confirmation → `GroupActionsController`. Screen tests
use `MemoryDocumentStore` with the real repository. Messages at the bottom go
through `showMessage` (`core/widgets/app_message.dart`), the clipboard through
`AppClipboard` (browsers may refuse it). The rules in Dart (`features/group_khatm/domain/`: limits, who may
claim/release/finish a juz, successor, even split, invite codes, deadlines)
and `firebase/firestore.rules`, tested by `firebase/test/run.sh` on the local
emulator (no npm packages; also a CI job). `GroupKhatmRepository` →
`FirestoreGroupKhatmRepository`; every write is built in
`data/group_writes.dart`, and `group_rules_emulator_test.dart` sends them
through the real rules. Firestore sits behind `DocumentStore`
(`core/firestore/`): a commit needs the server (no offline queue), a read
falls back to the phone's copy. A refused change is tried once more with the
newest group, then reported as `conflict`. Sign-in is anonymous
(`core/auth/`) and happens only when a user first uses an online feature.
Reporting (`showReportSheet`, one of four reasons, no free text): a member by
tapping them, the group from its menu (not by its owner); blocked users can't,
and a second report about the same thing is refused. Reports land in
`reports/` and are handled in the admin panel. Hiding a member (from their sheet) is local: `hiddenMembersProvider`
keeps their id in shared_preferences and `GroupKhatm.hiding` swaps the name for
"লুকানো সদস্য" on the group screen; nothing is written to the server.

Invite links: `https://<flavor's web.app host>/join/<code>` (`AppUrls.groupInvite`;
host in `AppConfig.webBaseUrl` and `inviteHost` in `build.gradle.kts`). The app
opens `/join/:code` with the code filled in and never joins by itself; on first
launch the link waits for onboarding. The code field also accepts a whole link.
Copy only: a share sheet needs a package. `firebase/hosting/` (section `hosting` in
`firebase.json`, local preview: `firebase emulators:start --only hosting
--project demo-deensathi`) has the page browsers show for a link, the privacy
policy and `/delete-account` (**drafts**: the contact address is marked `[[…]]`) and
`assetlinks.json` (this Mac's debug key for staging only; add the Play signing
fingerprint for prod).

Google sign-in and tracker sync (built; on in staging, off in prod; switches
`feature_google_sign_in` and `feature_tracker_sync`):
`AuthRepository.signInWithGoogle` links Google to the anonymous account (same
uid). If that Google account already has an account from another phone, this
phone moves to it, after deleting its own empty profile; while it is still in
groups the user must leave them first (`conflict`). Android uses the system's
account sheet (`GoogleAccountPicker`, `core/platform/google/`), which needs the
app's SHA-1 in Firebase and a new `google-services.json`; the web uses
Firebase's pop-up; iOS has no button yet. The email is shown on the account
screen only, never written to Firestore.

Tracker sync is a switch on the account screen, off until the user turns it on.
`users/{uid}/tracker/{yyyy-mm}` holds only `ticks: {"09_fast": true}`. The
phone remembers which ticks changed here (`TrackerSync`, prefs `tracker.sync`);
those win, the online copy decides the rest (`OnlineTracker.mergeInto`), and an
online copy it doesn't know (`syncStartedAt` differs) can only add ticks. It
reads when the app is opened or comes back after 15 minutes and sends single
ticks 3 seconds after the last one (`DocMerge`, so two phones can't wipe each
other's). Switching off works for the whole account and deletes the online
copy; signing out stops only this phone. Somebody who only syncs has a user
document without `displayName`. Staff can't read the tracker.

Account (`/settings/account`, `AccountScreen`; works with the switch off):
`AccountDeletionController` leaves every group (`deleteProfile`), deletes the
profile, then the sign-in; repeating it after a failure finishes the rest. A
blocked user only leaves the groups; a job must delete that profile. Data on
the phone stays. The online tracker is deleted first
(`TrackerSyncController.turnOff`). The screen lives in `features/account/`.

Admin panel, part 1 (moderation; tried on staging, not hosted yet): a separate
web build of this package, `flutter build web -t lib/main_admin_staging.dart`
(or `_prod`), with its own startup and router in `lib/app/admin/` and
`features/admin/`; nothing of it is in the app people install. English only,
texts in `AdminText` (not in the ARB files). `StaffGate` asks for Google
sign-in and the `role` claim, which only `tool/admin/set_role.py` can give
(service account key kept outside the repo; `--prod` for prod). Pages: open
reports (one card per person or group), one case (reset a name, block, reset
the group name, delete the group, close the reports), users, audit log (owner
only, last 50). Users: find one person or group by invite link or id, and
everyone blocked; each has a page (`/users/:uid`, `/users/groups/:id`) that
reports and the audit log also lead to. Names can't be searched and there is no
list of all users: the rules allow that to nobody. Every main page shows the
signed-in account and its role under the title. Moderators can't write names of
their own, only the fixed ones in `NeutralNames`, repeated in the rules (a test
compares them). Every action is one commit with an audit entry in
`admin/audit/entries/` and a mark in `admin/staff/marks/{uid}` that names it;
the rules refuse the action otherwise. Lists are read once and on "Refresh",
not live (free reads). Taking a role away works within an hour (the old sign-in
token). Before use in prod: turn on Google sign-in, deploy the rules, and host
the panel on its own Hosting site (the current one serves invites). Never
give the panel an offline copy (`tool/web/`): it must always be the newest version.

Feature switches (panel page for the owner, `jobs/`; tried on staging): the
panel queues all switches as one request in `admin/switches` (percentage per
platform); the job `publish-switches` checks it, updates Remote Config, mirrors
`feature_group_khatm` (on if anyone has it) and
`feature_tracker_sync` to `config/flags`, and writes
`admin/switchesLive` (live and previous values) and an audit entry. A bad
request is marked `refused` and the run fails, so GitHub emails.
`firebase/switches.json` is the one list of switches (tests compare the panel
with it, the job reads it): add a new feature there and in `FeatureSwitch`.
Default values stay the app's; the job owns only the switch parameters,
`emergency_online_off` and the conditions named `switch …`, so don't edit those
by hand in the console. The report button is published equal to Group Khatm.
"Stop everything online" writes `config/flags.emergency_online_off` straight
from the panel: the rules obey at once, the app's screens follow at the next
publishing. Workflow `publish-config.yml`: 8:37 PM daily for both projects, or
by hand; set-up steps in `jobs/README.md`.

Prayer-time editor (panel page for owner and reviewers, job
`publish-prayer-times`; tried on staging): one draft
at a time in `admin/prayerTimes` with minute offsets per district (±5) and
1 Ramadan (calculated, or a day around the tabular date: Feb 7–9 in 2027). The
district page shows calculated, live and new times for any day, in Bangladesh
time. Draft → approved by **somebody else** (reviewer or second owner; the
rules and the job both check) → `publishing` → `published`. The audit entry of
an approval names the draft's id, so a draft replaced meanwhile can't be
approved unseen. The job checks everything again, writes `district_offsets`
and `ramadan_start_bd` (don't edit those by hand in the console) and keeps the
previous values in `admin/prayerTimesLive`; bringing them back is a new draft
that needs approval too. Both jobs mark a request `publishing` before the app
gets anything; from then on it can't be withdrawn. Not built: comparing with
the official table by itself (the tables are still missing) and publishing to
10% first. `HijriCalendar`
(`core/calendar/`) is the one rule for Hijri dates and Ramadan days: an
announced start also moves the days before and after it (a day late gives
Sha'ban 30 days), until the end of that Hijri year. To correct a later month
with `hijri_offset_bd`, set 1 Ramadan back to "calculated" once Ramadan is over.

Messages (panel page for the owner, job `send-push`; tried on staging): one at
a time in `admin/pushQueue`, a Bangla and/or English text and one of the
screens in `firebase/push_screens.json` (tests compare it with `PushScreen` and
the app's router). Each text goes to its language topic (`lang-bn`, `lang-en`):
by country or district isn't possible, and there is no "send to my own phone",
because the app never gives its token to us; try a message in the staging
project first. Workflow `send-push.yml` runs at 4:40 PM or by hand. The job
sends only from 9 AM to 5:30 PM Bangladesh time (GitHub may start late; the
message then stays queued), phones that are offline until 7 PM never get it,
and a message older than two days is refused. It never retries: it marks the
message `sending` first, and a run that finds that mark reports it instead. Not
built: Khatm reminders and "group completed" messages.

Banner (panel page for the owner, job `publish-banner`; not tried on staging
yet, its rules aren't deployed): one short message on everybody's Home, Bangla
(required) and English, at most 200 characters, for 1, 3 or 7 more days or
until taken away. The request is `admin/banner`; an empty Bangla text takes the
message away. The job writes `announcement_banner` (`{"bn","en","until"}`,
`{}` = none; don't edit it by hand in the console). `until` is the last day it
is shown, by the phone's date. Each person can close it
(`AnnouncementController`, prefs `home.closed_announcement`); a different text
shows again.

Web app (PWA; built, tried in Chrome on this Mac only, not hosted yet):
`tool/release/build_web.sh staging|prod [base path]` makes `build/web-app-<flavor>/`
for any static host. `web/flutter_bootstrap.js` leaves out Flutter's own service
worker (it reloads open windows). Ours is `tool/web/sw.js`, plain JavaScript,
added by `finish_build.py`: core files at once (5 MB), the Arabic Quran and the
Zakaria translation quietly after the first visit (not with the browser's data
saver), everything else when first used, Google's versioned Firebase files too.
Every file is checked against its checksum, so two versions never mix; a new
version starts after all windows of the app are closed. In a browser
`installHintProvider` (`core/platform/web_app/`) suggests the Android app
(switch `banner_get_android_app`) or, on an iPhone, the guide `/install`; the
Home card can be closed, More keeps the row. `web/icons/*.svg` is the source of
the web icons (**provisional**, ours; the PNGs were made from it with `sips`).
**The Android launcher icon is still Flutter's logo: replace it before release.**

Backup and free-limit alert (`jobs/`, workflows `backup.yml`, `check-usage.yml`;
tested with the emulator only, never run on GitHub): `back-up` writes all online
data except the trackers into one file that only the owner's private key opens
(public key in the GitHub variable `BACKUP_PUBLIC_KEY`), kept 14 days, and stops
above 15,000 documents. **It refuses to run while the repository is public.**
`restore-backup`, by hand, only adds what is missing. A new top-level collection
must be added to `Backup.COLLECTIONS`. `check-usage` fails at 60% of a free
daily limit (Google bills some reads its numbers leave out). Set-up steps in
`jobs/README.md`.

Staging (`deen-sathi-staging`) has been set up since 2026-12-31 as in
`docs/staging-setup.md`: Google and anonymous sign-in, Firestore in
`asia-south1`, the rules, an owner and a reviewer. Tried there by hand with the
jobs run from a computer: switches, Group Khatm, reports and blocking, prayer
times with a second person's approval, messages to one phone (OnePlus, Android
11) with the app open and closed, and Google sign-in and tracker sync both ways
between that phone and Chrome. Not tried yet: switching sync off or deleting an
account that syncs, the workflows on GitHub (no key there), Hosting and invite
links that open the app, and other phones. Prod has no database, sign-in or
rules yet.

Still to do before switching Group Khatm on in prod: a contact address on the
web pages, deploy Hosting, set up prod like staging. How writes work: create,
join, new code and delete are batches; removing a member must also replace the
invite code; an even split is three writes (`lastJuz` `1-10`, `11-20`,
`21-30`); a claimed juz whose taker has left counts as free. A refused write
may report "maximum of 1000 expressions": the emulator says that while
explaining a refusal.

Shared app state lives in `core/`: `core/location/` (64 bundled districts from
`assets/data/districts.json`, slug ids such as `dhaka`, `coxs-bazar` — the keys
for offsets) and `core/settings/` (`AppSettings` in
shared_preferences: language, district, reminders, onboarded, crash reports). Both are loaded
in `bootstrap()` before the first frame.

Firebase core is connected: `bootstrap()` calls `Firebase.initializeApp` with
the flavor's `firebase_options_<flavor>.dart`; Android reads
`android/app/src/<flavor>/google-services.json`. Remote Config,
Crashlytics and FCM are in use. To regenerate, run `flutterfire configure`
with the project IDs from section 1.

Fonts: Hind Siliguri (400, 600, 700) and Amiri are bundled (OFL, licences in
`assets/fonts/`, shown on the licence page). Amiri also draws the Arabic that
translations quote. `fonts_test.dart` checks that every bundled text can be
drawn.

Android releases (`docs/release.md`): `tool/release/build_android.sh
prod|staging` builds obfuscated and keeps the symbols in `build/symbols/`. Prod
is signed with the upload key in `~/keys/deensathi-upload.properties` (or
`DEENSATHI_UPLOAD_KEY`) and stops without it; staging uses the debug key. Not
done: a release from CI, API key restrictions.

App Check (`core/platform/app_check/`): the Android app sends its proof (Play
Integrity in release builds, a debug token otherwise); nothing is registered or
enforced in Firebase yet. The web app and the admin panel don't use it, so
enforcing it for Firestore would lock them out.

### Branches

`main` = released code. `dev` = integration branch. Every task gets a feature
branch from `dev` (`feat/…`, `fix/…`, `chore/…`) and a pull request back into
`dev`; `dev` merges into `main` for releases. CI runs on every PR and on pushes
to `main` and `dev`.

---

## 5. Data sources

### Prayer times

- Calculate on device with `adhan_dart`.
- Bangladesh defaults: **Karachi method (18°/18°), Hanafi Asr**.
- **Sehri end = Fajr start** (the Islamic Foundation dropped its 3-minute
  buffer in 2025).
- 64 district coordinates bundled as JSON.
- Calibrate against the Islamic Foundation's district tables: store per-district
  minute offsets in Remote Config (never hard-coded). 2026 tables are the test
  data now; the 2027 tables usually appear mid/late January.
- Outside Bangladesh: method chosen by country (Muslim World League fallback),
  user can override.
- CI regression test: all 64 districts within 1 minute of the official table.

### Quran

- **Arabic:** Tanzil Uthmani text, CC BY 3.0. Use **verbatim**; credit and link
  tanzil.net.
- **Bangla (two, the user chooses):** Dr. Abu Bakr Muhammad Zakaria, King Fahd
  Quran Printing Complex (`bengali_zakaria`, v1.1.1), and Rowwad Translation
  Center (`bengali_rwwad`, v1.1.4), both via **QuranEnc.com**. Conditions: no
  modification, credit publisher and QuranEnc, show the version number, keep it
  updated, report errors to QuranEnc, no inappropriate ads.
- **English:** Saheeh International (`english_saheeh`, v1.1.2, publisher Noor
  International Center) via QuranEnc, same terms.
- **Metadata** (surah names, ayah counts, juz and 604-page boundaries): Tanzil
  metadata. Bangla surah names written by us.
- Build script `tool/quran/build_quran.py` (Python standard library):
  `fetch` downloads into `tool/quran/sources/`, `build` writes split JSON to
  `assets/quran/` — `index.json`, `ar/NNN.json` (Arabic + juz/page/sajda),
  `tr/<key>/NNN.json` (translation text), `fn/<key>/NNN.json` (footnotes,
  loaded only when opened) — and `verify` (CI) checks counts and that every
  text is byte-identical to the source. Same files on every platform; opening
  Al-Baqarah loads ~280 KB (Zakaria's footnotes alone are 1 MB, so they stay
  separate). Bangla surah names: `tool/quran/surah_names_bn.json` (ours;
  review before release).
- CI check: 114 surahs, 6,236 ayahs, checksum identical to the source.
- **Never edit, trim or "fix" Quran or translation text in code.**
- Quran Foundation API (audio, tafsir) needs a server holding the secret → after Eid.

### Duas

Arabic + Bangla pronunciation + meaning + source on every dua, e.g. Iftar dua
(Sunan Abu Dawud 2357), Laylatul Qadr dua (Jami at-Tirmidhi 3513). All dua
content must be reviewed by a knowledgeable person before release.

### Sources screen text (required attributions)

- Quran text: Tanzil Project · CC BY 3.0 · unchanged · tanzil.net
- Bangla translation: Dr. Abu Bakr Muhammad Zakaria · King Fahd Complex ·
  QuranEnc.com · version 1.1.1
- Bangla translation: Rowwad Translation Center · QuranEnc.com · version 1.1.4
- English translation: Saheeh International · Noor International Center ·
  QuranEnc.com · version 1.1.2

---

## 6. Firebase

Two projects (`deen-sathi-staging`, `deen-sathi-35833`), Spark plan, Google Analytics
**off**. Android and web apps registered with the IDs in section 1. Each flavor
has its own `google-services.json` in `android/app/src/<flavor>/`. Options files
and JSON files are committed (public IDs); service account keys never are.

| When | Service | Notes |
|---|---|---|
| Week 2 | Crashlytics | Both projects |
| Week 2 | Remote Config | Parameters in section 9 |
| Week 2 | FCM | Topics: `bd`, `lang-bn`, `lang-en` (subscribed on device; no district topic, so the server never learns the district) |
| Week 3 | Auth | Anonymous + Google; add SHA-1/SHA-256 (debug for staging, Play signing for prod) |
| Week 3 | App Check | Play Integrity (Android), reCAPTCHA **v3** (web). Monitor mode, enforce in week 8 |
| Week 3 | Hosting | Privacy policy, account-deletion page; admin panel in week 6 |
| Week 4 | Firestore | Production mode; location **`asia-south1`** (permanent) |

Always test rules, config and jobs in staging first.

---

## 7. Users, roles and groups

### App users

| Type | Account | Can do |
|---|---|---|
| Guest | none (most users) | Everything offline; never touches the server |
| Named member | Firebase anonymous + display name | + Group Khatm (data tied to this phone) |
| Signed-in member | Google (Apple on iOS later), linked to the anonymous account | + tracker sync across devices |
| Blocked | flag set by a moderator | Offline only; can't create/join groups; name hidden |

No emails or phone numbers in Firestore. District stays on the device.

### Admin roles (Firebase custom claims, set by a job)

- **Owner:** everything. Cannot approve their own prayer-time draft.
- **Reviewer:** approves/rejects prayer-time drafts only.
- **Moderator:** reports, reset names, rename/delete groups, block devices.

Rule: whoever creates a prayer-time draft can never approve it.

### Group Khatm

- One type: **private, invite-only** (no directory, no search).
- Roles: **owner** (rename, settings, remove member, reassign juz, new invite
  code, hand over, delete) and **member** (claim/release own juz, mark done,
  leave, report). If the owner leaves without handing over, the longest-standing
  member becomes owner.
- Settings: name, deadline (10 days / 20 days / within Ramadan), split mode
  (members choose / split evenly), max members.
- Life cycle: active → completed (push to all; "start another round" keeps
  members) → archived (30 days after Eid or 30 days inactive, read-only) → deleted.
- Limits: a user joins ≤10 groups, owns ≤5; a group has ≤30 members.

### Firestore model

```
users/{uid}                     displayName (missing for someone who only syncs), provider,
                                blocked, groupIds (≤10), ownedGroupIds (≤5), syncEnabled,
                                syncStartedAt (only while sync is on)
users/{uid}/tracker/{yyyy-mm}   ticks: {"09_fast": true, ...}; only if sync is on
groups/{groupId}                name, ownerUid, splitMode, deadline, maxMembers, status,
                                round, inviteCode, createdAt, lastJuz (the juz a write changes),
                                members: {uid: {name, joinedAt, invite: code used}},
                                juz: {"1": {uid, status: claimed|done, at}, ...}, doneCount
inviteCodes/{code}              groupId   (get by exact code only; listing denied)
reports/{reportId}              target, reason, reporterUid, createdAt, status
                                (open | resolved | dismissed;
                                id = reporter_group_target: one report each)
config/flags                    online feature switches mirrored here so rules can read them
admin/audit/entries/{id}        action, targetId, actorUid, actorRole, at (never changed)
admin/staff/marks/{uid}         auditId of that person's newest action
admin/switches                  the owner's request: values, state (queued | publishing |
                                published | refused | withdrawn), refusal, byUid, at
admin/switchesLive              values, previous, at, emergencyOff (written by the job)
admin/prayerTimes               the draft: values {offsets, ramadanStart}, draftId, state
                                (draft | approved | rejected | withdrawn | publishing |
                                published | refused), refusal, byUid, at, reviewedBy, reviewedAt
admin/prayerTimesLive           values, previous, at (written by the job)
admin/banner                    the message for Home: bn, en, until ("yyyy-MM-dd" or ""), state
                                (as admin/switches), refusal, byUid, at
admin/bannerLive                bn, en, until, at (written by the job)
admin/pushQueue                 the message: texts {bn, en: {title, body}}, route, state
                                (queued | sending | sent | withdrawn | failed), problem, byUid, at
```

- **One group = one document** → opening a group costs one read.
- Invite codes: long and random (≥128 bits).
- Security rules: members write only their own juz and member entry; only the
  owner changes settings; `ownerUid` changes only via handover; writes to an
  online feature are denied when `config/flags` has it off. Leaving a group,
  deleting an own group and deleting the account always work (a blocked
  user's account is deleted by a job).
- Every rule has an emulator test in CI.
- App shows cached group data when a read fails (offline or quota exceeded).

---

## 8. Scheduled jobs (Spring Boot CLI on GitHub Actions)

All times Bangladesh (UTC+6). Rule: maintenance runs after Isha (users are at
Taraweeh); **never send pushes during Taraweeh**.

| Job | When | Cron (UTC) |
|---|---|---|
| Backup (encrypted, kept as private workflow artifact) | 8:37 PM | `37 14 * * *` |
| Config publisher (validated drafts → Remote Config + `config/flags`, audit log) | 8:37 PM | `37 14 * * *` |
| Offset pipeline (watch for Islamic Foundation tables, parse, validate, create draft) | 8:37 PM, January only | `37 14 * * *` |
| Auto-moderation scan (Bangla/English word list → report queue) | 8:37 PM | `37 14 * * *` |
| Firestore usage check (alert near the free limit) | 1:45 PM | `45 7 * * *` |
| Push job (Khatm reminders, group completed, queued messages) | 4:40 PM | `40 10 * * *` |
| Moon-sighting watcher | Maghrib → 11 PM on 29 Sha'ban and 29 Ramadan | manual / dated |
| Emergency publish | immediately | `workflow_dispatch` |

Every job also has a manual `workflow_dispatch` trigger. Odd minutes avoid
GitHub's busy top-of-hour. Keep private-repo Actions minutes low (cache Gradle).

### Moon-sighting watcher

- Two pre-validated Remote Config drafts: "starts tomorrow" / "starts the day after".
- From 6 PM, every 2 minutes, check BSS + two major news sites + Islamic
  Foundation pages. Classify each article: sighted / not sighted / unclear
  (keyword rules in Bangla and English).
- Publish only if **BSS + at least one other source agree**, after a
  **15-minute veto window** (push to the owner with Cancel). The "Ramadan starts
  tomorrow" push goes out on publish.
- Disagreement or nothing by 10 PM → publish nothing, keep the default, alert the owner.
- Same pipeline for Eid. Backtest against the 2026 announcements before use.

### Offset pipeline safety gates (all must pass to auto-draft)

All 64 districts × 30 days present; every time within ±3 min of `adhan_dart`;
smooth day-to-day change (≤2 min); consistent per-district offset; Dhaka day 1
matches news-reported times. Then staged publish (10% → wait 2 h → 100%) with a
30-minute veto. Any failed gate → draft + alert, nothing published.

---

## 9. Remote Config and feature switches

Parameters: `ramadan_start_<country>`, `hijri_offset_<country>`,
`district_offsets` (JSON), `announcement_banner` (JSON), and one boolean per
switchable feature. Conditions by platform (Android/web/iOS), country, app
version and percentage rollout. The app ships **safe built-in defaults**, fetches
on open, and listens for live updates. One `FeatureFlags` service is the only
code that reads Remote Config; screens check e.g. `flags.groupKhatm`.

| Group | Features | Switchable? |
|---|---|---|
| Core | Prayer times & countdown, reminders, Quran reader | **No — locked on** |
| Ramadan tools | Khatm planner, tracker, duas, tasbih, Qibla, Last 10 nights, widget | Per platform |
| Online | Group Khatm, tracker sync, Google sign-in, report button | Per platform + % rollout |
| Banners | Announcement, "Get the Android app" (web) | Per platform |
| Emergency | Turn off all online features | Publishes immediately |

- Hidden feature = tab/tile removed; deep links show "এই ফিচার এখন বন্ধ আছে";
  local data kept.
- The report button cannot be off while Group Khatm is on.
- Normal publishing happens with the 8:37 PM run; "Publish now" is for
  emergencies (with confirmation). Every change is audit-logged with rollback.

---

## 10. Admin panel

Flutter Web on Firebase Hosting, English UI, Google sign-in + admin custom claim,
2-Step Verification required on admin Google accounts. Screens: Prayer times
(district offsets with preview vs official table, Ramadan start, draft → review →
publish, rollback), Feature switches, Moderation (report queue, groups, reset
name, block device, delete group), Push notifications (compose, audience by
country/district/language/platform, queue, test to own phone), Users, Audit log.

Prayer-time editor safety: offsets limited to ±5 min, Ramadan date only Feb 7–9,
preview before publish, two-person approval, one-click rollback. The admin panel
writes drafts/requests to Firestore; the jobs validate and publish.

---

## 11. Design

Design canvas (for the owner): https://claude.ai/artifact/THB6q5wKYxs2SRZvCwoBrk
— pages: App screens, Responsive layouts, Web & PWA, Admin panel, Foundations
(style guide, responsive rules, app icon). Ask the owner for screenshots or
details of a screen when needed.

### Tokens (already in `core/theme/`)

| Token | Hex | Use |
|---|---|---|
| primary | `#1F3A7A` | cobalt: hero card, buttons, active nav, links |
| primaryDark | `#172C5E` | pressed/hover |
| primarySoft | `#E4E9F5` | selected rows, icon circles |
| onPrimaryMuted | `#D4DAF0` | secondary text on cobalt |
| accent | `#E0A231` | gold: progress, highlights — fills only |
| accentText | `#8A5A00` | gold-toned text |
| accentSoft / onAccentSoft | `#FBF0DA` / `#5C3D00` | notice cards |
| background | `#F3F6F4` | screen background |
| surface | `#FFFFFF` | cards, nav bar |
| ink / inkMuted | `#13231F` / `#50605B` | main / secondary text |
| outline / divider | `#DCE4E0` / `#EEF2F0` | borders / separators |
| danger | `#9E2A22` | destructive actions |

Type: Hind Siliguri (Bangla + Latin), Amiri (Arabic), bundled as assets.
Scale: countdown 46/700, headline 24/700, title 20/700, section 17/700, body
15/400, label 13/600, caption 12/400, button 16/700, Arabic 26 (line height 1.9).
Radius: inputs/buttons 12–14, cards 16, hero 20. Bangla digits on every number
when the language is Bangla.

### Screens (all designed)

Splash · Onboarding (language, location, reminders) · Home · Last 10 nights home
· 30-day timetable · Quran list · Quran reader · Khatm planner · Tracker · Duas ·
Qibla · Tasbih · More · Settings · Prayer-time settings · Name & sign-in sheet ·
Group list · New group · Group detail (30-juz grid) · Join group · Report sheet ·
Account & sync (with deletion) · Sources · States (offline, server busy, no
location, empty) · Widgets (Android 2×2, 4×2, 4×1; iOS small/medium/lock screen)
· PWA home + iPhone install guide · Tablet and desktop layouts · Admin screens.

### Responsive and platform rules

- Layout by width, never by platform: **<600** bottom nav, one column;
  **600–839** navigation rail, two columns; **≥840** rail (tablet) or 240-wide
  sidebar (web ≥1200), 2–3 columns, content max 1160.
- Smallest screen to support: iPhone SE 375×667 (compact home layout).
- `SafeArea` everywhere; never hard-code status bar heights.
- Touch targets ≥48; survive 200% system text size (min heights, countdown shrinks).
- Phones portrait only; tablets and web rotate.
- Adaptive dialogs/switches, platform page transitions, native share sheet,
  light haptic on tasbih taps. Exact-alarm and battery-saver help: Android only.

---

## 12. Security checklist

- No secrets in the app; restrict Firebase API keys to the app's package + SHA.
- App Check on Firestore (and verified on any future server).
- Release builds: `--obfuscate --split-debug-info`; tokens in secure storage;
  no personal data in logs.
- Firestore rules = backend security; emulator tests in CI.
- Tracker data reveals religious practice → treat as sensitive: opt-in sync,
  minimum data, deleted with the account.
- Moon-watcher classifier reads untrusted news text: only fixed outputs
  accepted, two sources must agree, veto window.
- Service account (Remote Config, Firestore, Cloud Messaging and reading usage only) lives in GitHub encrypted
  secrets. Play App Signing; upload key only in CI secrets; pinned action versions.
- Before launch: OWASP Mobile Top 10 review, rules audit, App Check enforcing.

---

## 13. Development plan (8 h/day, 5 days/week)

Check items off here as they're merged.

### Week 1 · Nov 30 – Dec 6 · Foundation and prayer engine
- [ ] Day 1 skeleton running in both flavors, CI green (starter)
- [ ] 64-district JSON + onboarding flow (language → location → reminders)
- [ ] `AdhanPrayerTimesRepository` (Karachi, Hanafi, Sehri = Fajr, adjustments) replacing the placeholder
- [ ] Regression test vs Islamic Foundation 2026 tables (all 64 districts, ±1 min)
- [ ] Home screen + 30-day timetable from real data

### Week 2 · Dec 7 – 13 · Notifications, Remote Config, Quran
- [ ] Notification scheduler: channels, exact-alarm flow, reschedule after reboot, battery help screen; iOS 64-notification limit handled by rescheduling
- [ ] Remote Config (offsets, Ramadan start, feature switches, banner) + `FeatureFlags` service; Crashlytics; FCM topics
- [ ] Quran build script → SQLite (+ per-surah JSON); CI checksum test
- [ ] Quran reader, surah/para lists, last read, bookmarks, footnotes
- [ ] Khatm planner

### Week 3 · Dec 14 – 20 · Finish v1, closed test
- [ ] Tracker, duas, tasbih, Qibla
- [ ] Settings, prayer-time settings, Sources, privacy policy on Hosting
- [ ] Hardening: obfuscation, App Check (monitor), key restrictions
- [ ] Release pipeline (signing, Fastlane to internal track) — owner handles Play Console
- [ ] Closed test starts Dec 18 (owner); real-device testing (Xiaomi, Samsung, low-end)
- [ ] Firebase Auth (anonymous + Google) in the app

### Week 4 · Dec 21 – 27 · Group Khatm
- [ ] Firestore model + security rules + emulator tests in CI
- [ ] Invite links (random codes, App Links), join flow
- [ ] Group screens (list, create, detail with 30-juz grid, join), report + block
- [ ] Tester fixes

### Week 5 · Dec 28 – Jan 3 · Jobs and extras
- [ ] Spring Boot CLI jobs project + GitHub Actions + secrets
- [ ] Config publisher job (validation, `config/flags` mirror, audit, rollback)
- [ ] Push job; nightly encrypted backup + tested restore
- [ ] Android home-screen widget; Last 10 nights mode
- [ ] Apply for production Jan 2 (owner)

### Week 6 · Jan 4 – 10 · v1 launch, admin part 1
- [ ] v1 release (online features switched off)
- [ ] Admin panel: Flutter Web on Hosting, admin claims, audit log, moderation, users, push composer
- [ ] In-app account deletion + web deletion page

### Week 7 · Jan 11 – 17 · Group Khatm live, prayer-time editor
- [ ] v1.1: Group Khatm on (20% → 100%)
- [ ] Admin prayer-time editor + feature switches screen
- [ ] Offset pipeline job; check the 2027 Islamic Foundation tables
- [ ] Daily Firestore usage alert; start tracker sync
- [ ] PWA weekend task (Sat Jan 16): web versions of platform interfaces, web DB, per-surah Quran loading

### Week 8 · Jan 18 – 24 · Sync and moon watcher
- [ ] Tracker sync (opt-in, one doc per user per month); v1.2 release
- [ ] Moon-sighting watcher + 2026 backtest
- [ ] Security review: rules audit, App Check enforce, dependency scan
- [ ] PWA weekend task (Sat Jan 23): hosting + rewrites, `assetlinks.json`, App Check web, Analytics off on web, deploy job

### Week 9 · Jan 25 – 31 · Buffer and PWA launch
- [ ] Moon-sighting night dry run on staging
- [ ] Quota-exceeded fallbacks verified
- [ ] PWA: Workbox service worker, manifest/icons, Bangla loading screen, iPhone install guide, Android banner, device testing → launch ~Jan 28
- [ ] Store listing refresh (owner)

### Feb 1 – 7 · Freeze
Monitoring only. Set the Bangladesh default start date from the Islamic
Foundation. Moon watcher ready for the committee evening.

### If time runs short, cut in this order
Admin dashboard → content module → PWA (move after Eid) → widget → Last 10
nights mode. **Never** cut accurate prayer times, reliable reminders or
moderation for Group Khatm.

---

## 14. How to work on this repo (instructions for Claude Code)

1. **One task from section 13 per session.** Small branch, small pull request.
2. **Before saying a task is done:** `dart format .`, `flutter analyze` (zero
   issues, infos included), `flutter test` all pass (outside Bangladesh:
   `TZ=Asia/Dhaka flutter test`, as in CI). Add tests for every domain
   rule, controller and repository you touch.
3. **Follow `CONVENTIONS.md` strictly** — especially no inline colours, sizes,
   URLs, routes or strings; logic out of `build()`; widgets never call data
   sources directly.
4. **New user-facing text** goes into both `app_bn.arb` and `app_en.arb`.
   Bangla is the default language.
5. **Ask before:** adding a package, changing the architecture, changing
   anything in sections 1, 3, 7 or 9, or touching Firebase project settings.
6. **Never:** modify Quran/translation text; add paid services or Blaze-only
   features; commit service account keys; ship the placeholder repository;
   send pushes during Taraweeh hours; hard-code prayer offsets or the Ramadan date.
7. **Web and iOS must keep compiling** even though they ship later: guard
   platform code behind `core/platform/` interfaces.
8. When a task reveals a decision this file doesn't cover, propose it, and once
   the owner agrees, record it in the Decision log.
9. Commits use Conventional Commits (`feat:`, `fix:`, `chore:`, `test:`).

---

## 15. Decision log

| Date | Decision |
|---|---|
| 2026-11-27 | Ramadan 2027 launch; Bangla-first, ad-free, privacy-first positioning |
| 2026-11-27 | Flutter front end; Spring Boot preferred for backend (server deferred to after Eid) |
| 2026-11-28 | Primary colour cobalt `#1F3A7A` with gold accent (Islamic architecture: blue + gold + white) |
| 2026-11-28 | $0 stack: Firebase Spark + Spring Boot CLI jobs on GitHub Actions; Android-first, iOS later |
| 2026-11-28 | Prayer times on device (`adhan_dart`), calibrated to Islamic Foundation tables via Remote Config |
| 2026-11-28 | Quran: Tanzil Arabic + QuranEnc translations (licence-safe), bundled offline |
| 2026-11-28 | Scheduled maintenance after Isha; pushes never during Taraweeh |
| 2026-11-28 | Full custom admin panel (Flutter Web); feature switches with core features locked |
| 2026-11-28 | PWA Lite added (no reminders/widget on web) |
| 2026-11-28 | Name: দ্বীন সাথী · Deen Sathi; package `com.studio71.deensathi`; Dart package `deensathi` |
| 2026-11-28 | Git flow: `main` (releases) ← `dev` (integration) ← feature branches; PRs target `dev` |
| 2026-11-28 | Firebase deferred to week 2: the Day 1 skeleton runs without `firebase_core` |
| 2026-11-28 | Flutter 3.38.6 pinned in CI; Riverpod 3, go_router 17, dio 5 |
| 2026-11-29 | Prayer times are absolute instants shown in the device's local zone; Dhaka is the default location until onboarding |
| 2026-11-29 | Prod Firebase project is `deen-sathi-35833` (`deen-sathi` was taken); public web address `deen-sathi-35833.web.app` |
| 2026-11-29 | Firebase core connected ahead of week 2 (both flavors, Android + web) |
| 2026-11-29 | District coordinates from nuhil/bangladesh-geocode (MIT, credited in the JSON); district slug = Remote Config / FCM key |
| 2026-11-29 | App-wide settings and district data live in `core/`; onboarding requires an explicit district choice (no preselection) |
| 2026-11-29 | GPS via `geolocator` behind `core/platform/location/`; coarse permission only; GPS maps to the nearest district (≤100 km from its HQ, else "outside Bangladesh") — only the district id is stored |
| 2026-11-29 | Hijri date = tabular calendar + `hijri_offset` (default −1 for Bangladesh: matches 1 Ramadan 19 Feb 2026 and Eid 21 Mar 2026); Ramadan start derived from it (default 9 Feb 2027) until Remote Config |
| 2026-11-29 | Outside Ramadan the Home countdown shows the next prayer; in Ramadan, Sehri/Iftar |
| 2026-11-29 | Remote Config parameter names fixed in `FlagKeys` + `firebase/remoteconfig.template.json`; invalid values fall back to defaults; a district offset entry with any invalid value is ignored whole; announced Ramadan start must be within 3 days of the calculated one |
| 2026-11-29 | Khatm planner: daily target = ceil(remaining ÷ days left) (day 1 = 21, not 20, so 30 days cover 604 pages); log stored per date so an announced Ramadan start keeps it correct |
| 2026-11-29 | Two Bangla translations shipped (Zakaria and Rowwad), the user chooses; English = Saheeh International; all via QuranEnc API |
| 2026-11-29 | Quran build script in Python (stdlib only, downloads via curl); juz page table in the Khatm planner verified against Tanzil metadata |
| 2026-11-29 | Quran data = split JSON on every platform (no SQLite/drift for the Quran): least memory and load time; footnotes in separate files loaded on demand |
| 2026-11-29 | Prayer-time settings: user method/madhab override and ±10 min hand adjustments (Fajr, Maghrib, Isha) on top of the remote district calibration |
| 2026-11-29 | Riverpod stays 3.3.2 (3.5 needs Dart 3.12); the router listens to the prayer-times chain to avoid a 3.3 mid-frame rebuild when hidden screens resume |
| 2026-11-30 | url_launcher added behind `LinkOpener` (https only); Android declares an https VIEW query |
| 2026-11-30 | Tracker: 8 daily items stored per date on the device; earlier days editable, future days not; streak = consecutive days with the fast ticked (today counts once ticked) |
| 2026-11-30 | Duas: bundled JSON with a `reviewed` flag; only duas with a hadith source (no fasting niyyah wording, which has none); copy to clipboard instead of share for now |
| 2026-11-30 | Tasbih: target 33 per dhikr, counts kept until reset, daily total resets at midnight; haptic via Flutter's HapticFeedback (no package) |
| 2026-11-30 | Qibla: bearing from the district HQ (no GPS needed); live compass behind `CompassService`, plugin pending approval |
| 2026-11-30 | flutter_qiblah 3.2.0 (+ flutter_compass_v2 declared directly) for the live compass; its ACCESS_FINE_LOCATION is removed in the manifest (coarse only) |
| 2026-11-30 | Reminders: flutter_local_notifications + timezone (UTC only); plan 10 days ahead and re-plan on every launch/change; SCHEDULE_EXACT_ALARM asked in Settings (not USE_EXACT_ALARM, which Play restricts); prayer reminder = plain notification, no adhan sound yet |
| 2026-12-24 | Last 10 nights: a night starts at Maghrib of the day before, so the mode starts at Maghrib on the 20th fast; by day it shows the coming night |
| 2026-12-24 | home_widget 0.10 (approved) for the Android widgets: native layouts, all rules and wording prepared in Dart 30 days ahead; countdown = system `Chronometer` (no per-minute wake-ups); iOS deployment target 13 → 15 (home_widget needs 14, Firebase already needed 15) |
| 2026-12-24 | Push topics are `bd`, `lang-bn`, `lang-en` only: a `district-<name>` topic would tell Google the user's district |
| 2026-12-24 | Crash reports on by default with an off switch in Settings; the privacy policy and Play Data safety form must mention Crashlytics and FCM |
| 2026-12-24 | firebase_crashlytics 6.0.1 and firebase_messaging 17.0.1 pinned exactly: later versions need Flutter 3.44 (CI uses 3.38.6) |
| 2026-12-24 | Group Khatm rules need extra fields: `ownedGroupIds`, `inviteCode`, `members.*.invite`, `round`, `lastJuz`; a member entry must carry the current invite code, and removing a member replaces the code, so they can't rejoin with the old link |
| 2026-12-24 | Rule tests use Node's test runner and the emulator's REST API (no npm packages) |
| 2026-12-24 | firebase_auth 7.0.1 and cloud_firestore 7.1.0 pinned (last versions for Flutter 3.38.6); group changes never queue offline, so nobody thinks they hold a juz the server later refuses |
| 2026-12-24 | Kotlin Gradle plugin 2.2.20 → 2.3.21: firebase_auth's Android library is built with Kotlin 2.4, which 2.2 can't read |
| 2026-12-28 | Hiding a member is per phone and reversible, applies in every group and is never sent to the server |
| 2026-12-28 | Invite links use each flavor's Firebase Hosting address and only fill in the code; the user still taps Join |
| 2026-12-28 | Deleting the account keeps finished juz and reports with only the random id; if Firebase refuses to delete an old anonymous sign-in, the app signs out and an empty id stays |
| 2026-12-30 | Admin panel = separate entry points in this package (shares theme, widgets and rules code), built moderation first; its own router and English-only texts |
| 2026-12-30 | Moderation writes go straight to Firestore under the rules, not through a job: a report shouldn't wait for the nightly run; each action must carry an audit entry in the same commit |
| 2026-12-30 | Moderators reset names to fixed texts instead of typing new ones; roles are set by a script run by the owner, not by a scheduled job |
| 2026-12-30 | Feature switches: percentage per platform (Android, web) through Remote Config conditions on the app id; the server flag is on as soon as anyone has the feature |
| 2026-12-30 | Emergency stop goes from the panel straight to `config/flags` (rules obey at once); "publish now" = running the workflow by hand on GitHub, so the panel never holds a GitHub token |
| 2026-12-30 | Jobs live in `jobs/` (Spring Boot 4.2, Java 17, Gradle); plain REST calls with the JDK's HTTP client instead of Google's client libraries |
| 2026-12-30 | Prayer-time drafts are approved by a different person than the author, so one owner alone can't publish: a second person needs the owner or reviewer role |
| 2026-12-30 | Jobs mark a request `publishing` before changing Remote Config, so a withdrawal can't leave the app with values nobody recorded |
| 2026-12-30 | Messages are sent at most once: a run that stops midway is reported, not repeated; the job itself refuses to send outside 9 AM–5:30 PM Bangladesh time |
| 2026-12-30 | Users page = look up one person or group by invite link or id; no list, count or name search of all users, to keep them private and save reads |
| 2026-12-31 | google_sign_in approved; only its Android part (`google_sign_in_android` 7.2.11, last for Flutter 3.38.6) is used, because the full package loads Google's script for every web visitor |
| 2026-12-31 | Tracker sync: this phone's own changes win, tick by tick; switching it off deletes the online copy for all phones; an account that only syncs needs no name |
| 2026-12-31 | firebase_app_check 0.5.1 pinned (last for Flutter 3.38.6); Android first, monitor only; the web needs a reCAPTCHA key and Google's script, decided separately |
| 2026-12-31 | The Play upload key stays on the owner's computer, outside the repository; releases are built there with a script, not in CI |
| 2026-12-31 | Home banner: published by the nightly job like the switches, ends by itself after its last day, and people can close it (remembered on the device only) |
| 2026-12-31 | Web offline copy is a small service worker of our own instead of Workbox: no npm packages, about 150 lines, tested with Node |
| 2026-12-31 | Backups: encrypted for a key only the owner has, without trackers, 14 days, only from a private repository; restoring never overwrites |
| 2026-12-31 | Bundled fonts: only the weights the type scale uses (about 1.2 MB) |
