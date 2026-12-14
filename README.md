# Motionfit

**An offline-first fitness tracker for Android and iOS: daily steps, workouts,
running and personal goals.**

Motionfit keeps a simple, private record of your movement: count steps, log
workouts, run with a timer and live step count, set daily goals, and see how you
are doing across the day, week and month. Everything is stored on your phone —
there is no account, no server and no internet permission.

> **Status:** Flutter + drift migration (`2.0.0+3`, versionCode 3) lives in
> [`flutter/`](flutter/) on branch `flutter-migration` for Android and iOS. The
> legacy native Android app (`2.0.0`, versionCode 2) remains in [`app/`](app/)
> and [`benchmark/`](benchmark/) until parity sign-off and a separate cleanup
> decision. See [`docs/migration/PARITY.md`](docs/migration/PARITY.md) for the
> parity matrix, gaps and manual release tasks.

---

## Features

| Feature | Status |
|---|---|
| Five-tab navigation: Today, Run, Workouts, Progress, Settings | Available |
| Today dashboard: steps ring, workout time, workout count, recent workouts | Available |
| Steps detail: selected-day total, manual entry/calibration, history, tracking status | Available |
| Optional automatic daily step counting from the device step counter, with a foreground service | Available on Android devices with a step-counter sensor; iOS counts steps while the app is active (`CMPedometer`) |
| Running mode: monotonic timer, live steps, rolling cadence, pause/resume, stop confirmation, recovery | Available; timer-only when the sensor is unavailable. On iOS runs are app-active |
| Workout logging: add, view, edit, delete, filter by type | Available |
| Exact Running duration and step metadata on saved workouts | Available |
| Daily step goal and daily workout-minutes goal, with progress and percentages | Available |
| Progress summaries for day / week / month, with charts and a seven-day step history | Available |
| Skippable first-run onboarding with privacy and permission education | Available |
| Optional daily reminder (local notification) | Available |
| Settings, including automatic-tracking status and a confirmed "clear all data" action | Available |
| Accessibility/layout checks at 360dp and 1.3× font scale | Automated checks cover key screens; full TalkBack/VoiceOver audit is not run |
| GPS, routes, distance, pace or calorie estimation | **Not included** |
| Accounts, cloud sync, analytics or network requests | **Not included** |
| HealthKit / Health Connect integration | **Not included** (not present in the native app) |

## Screenshots

Screenshots in [`docs/screenshots/`](docs/screenshots/) were captured from the
native 2.0.0 debug build. The Flutter app reproduces the same Wise design system;
recapture screenshots from the Flutter build before publishing.

## Tech stack (Flutter app)

* **Flutter 3.50.3 / Dart 3.14** — single codebase for Android and iOS.
* **Riverpod 3** with codegen (`riverpod_generator`), immutable **Freezed 4**
  state, one controller/provider per feature and explicit one-shot events.
* **go_router** with typed routes: a four-branch `StatefulShellRoute` (Today,
  Workouts, Progress, Settings) plus top-level Run, Steps, Goals, Onboarding and
  Workout edit routes.
* **drift 2.36** over the existing SQLite file `fitness_tracker.db` (schema
  version 3, same five tables/indexes as Room, `room_master_table` and
  `user_version = 3` preserved) with DAOs per feature and generated schema tests.
* **Wise design system** as Flutter `ThemeExtension` tokens and reusable widgets
  in `lib/core/theme/` and `lib/shared/widgets/`, with a gallery and golden tests.
* **Platform bridge:** one MethodChannel
  (`io.github.praneetx.motionfit/platform`) and one EventChannel
  (`io.github.praneetx.motionfit/events`). Android Kotlin lives in
  `flutter/android/app/src/main/kotlin/io/github/praneetx/motionfit/` (foreground
  `ActivityTrackingService`, receivers, `NativeStore`, notification channels
  `activity_reminders`/`automatic_step_tracking`, IDs 1001/1002, legacy intent
  extras preserved). iOS Swift lives in `flutter/ios/Runner/AppDelegate.swift`
  using `CMPedometer`, `UNUserNotificationCenter` and app settings links.
* **No network client, analytics, crash-reporting or advertising dependency.**
  `flutter/tool/audit_dependencies.sh` rejects banned production packages and
  checks Android permissions and iOS privacy declarations.

## Offline-first and privacy

* Release builds declare **no `INTERNET` permission** on Android — verified by
  `flutter/tool/check_release_manifest.sh`. The Flutter template's debug/profile
  overlays add `INTERNET` only for hot reload/VM-service tooling.
* No accounts, no sign-in, no analytics, no advertising SDKs, no crash-reporting
  SDKs.
* All data lives in a local SQLite database on the device. On Android the file
  path, schema and `tracking_status` preferences are unchanged from native 2.0.0
  so an in-place upgrade keeps user data.
* Android permissions are limited to optional features: notifications, activity
  recognition (step counter), boot-completed reminder rescheduling, and the
  foreground service for optional automatic tracking/Running. No location
  permission.
* iOS declares only `NSMotionUsageDescription`; `PrivacyInfo.xcprivacy` declares
  no tracking, no tracking domains, no collected data and required-reason API
  categories. No location, health, background-mode or tracking keys.
* Read [PRIVACY.md](PRIVACY.md) for the draft privacy policy.

## Requirements

* Flutter **3.50.3** stable (Dart 3.14) on the `PATH`
* **JDK 17 or newer** and Android SDK platform **android-37** (`compileSdk 37`,
  `minSdk 26`, `targetSdk 36`)
* Xcode with iOS 15+ deployment target for iOS builds (macOS only)
* A step-counter sensor for automatic steps; the app still works without one

## Build, run and test (Flutter)

```bash
cd flutter
flutter pub get --enforce-lockfile

# Static analysis
flutter analyze

# Unit + widget tests (goldens are excluded on CI; run locally with: flutter test)
flutter test --exclude-tags golden
flutter test

# Offline / privacy / release manifest audits
bash tool/audit_dependencies.sh
bash tool/check_release_manifest.sh

# Debug APK / run on a connected device
flutter build apk --debug
flutter run -d emulator-5554

# Integration smoke + performance harness on an emulator/device
flutter test integration_test/app_test.dart -d emulator-5554
flutter drive --debug --no-dds -d emulator-5554 \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/performance_test.dart

# Release build (signing config is template debug key until a keystore is configured)
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build ios --release --no-codesign   # macOS only
```

On Windows hosts where Application Control blocks `gen_snapshot.exe`, run
codegen with `dart run build_runner build --force-jit` (generated files are
committed). Release/profile AOT builds must run on CI or a trusted host.

CI workflows:

* [`.github/workflows/flutter-ci.yml`](.github/workflows/flutter-ci.yml) — Linux
  analyze/tests/audits/debug + release APK/manifest check; macOS iOS no-codesign
  build.
* [`.github/workflows/flutter-release.yml`](.github/workflows/flutter-release.yml)
  — manual/tag workflow attaching release APK, AAB, split-debug symbols and
  unsigned iOS app archive.

## Legacy native Android app

Native code is kept on this branch until parity sign-off (D1). It still builds
and tests with the original Gradle setup:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'   # JDK 17+
.\gradlew.bat :app:assembleDebug
.\gradlew.bat :app:testDebugUnitTest
.\gradlew.bat :app:connectedDebugAndroidTest   # needs a device/emulator
```

See [`docs/setup.md`](docs/setup.md), [`docs/architecture.md`](docs/architecture.md),
[`docs/testing.md`](docs/testing.md) and
[`docs/migration/PARITY.md`](docs/migration/PARITY.md).

## Automatic step counting

Automatic counting is opt-in from onboarding or Settings. It uses only the
platform step counter (`TYPE_STEP_COUNTER` on Android, `CMPedometer` on iOS); the
app does **not** sum step-detector events or accelerometer peaks and has no
detector fallback.

* The daily total is stored once per calendar date with a raw sensor checkpoint.
  Sensor readings add only the delta from that checkpoint.
* A manual total is an explicit calibration: it replaces the total; when automatic
  tracking is on and a raw reading is available, that reading becomes the new
  checkpoint, so the next sensor reading cannot silently undo the correction.
* On Android, when automatic counting is enabled, activity access is granted,
  notifications are allowed, and the platform accepts the foreground service, a
  low-importance persistent notification stays visible while tracking. The
  Settings/Steps status shows `Active` only when that service actually starts.
* If notifications are denied or the foreground service is rejected, the truthful
  fallback is `App-open only`: steps count while a Motionfit screen is open.
  On iOS automatic counting is app-active only; there is no always-on background
  step service.
* If activity/motion access is denied or no step counter exists, automatic
  counting is `Unavailable`; manual entry and workouts still work.
* There is no guaranteed background tracking on every Android/OEM configuration.
  A force-stop, reboot, battery optimisation or OEM policy can stop or delay
  tracking. See [docs/limitations.md](docs/limitations.md).

## Running mode

Running records only a timer, live steps and a rolling cadence. It has **no GPS,
location, routes, distance, pace or calorie data**.

* Start, pause, resume and stop are explicit; stop asks for confirmation before saving.
* The timer uses monotonic elapsed time and pauses correctly. The in-progress
  session is persisted so ordinary backgrounding, rotation and process death do not
  duplicate the workout.
* If the process or device restarts, the run is marked interrupted. Recovery offers
  Resume, Finish and save, or Discard; downtime is never added to the timer.
* Finish inserts exactly one `Running` workout and deletes the session in one SQLite
  transaction. A second finish cannot create a second workout.
* If activity/motion access is denied or the device has no step counter, the timer
  still works as a timer-only run. Steps and cadence show `—` rather than fabricated
  values.
* Cadence is a rolling 30-second estimate and shows `—` until enough valid sensor data
  exists.
* Android Running notification has exactly Pause/Resume and Stop actions. Stop opens
  the Running screen's confirmation instead of silently saving.

## Project structure

```
.
├── flutter/                       # Flutter + drift app (Android + iOS)
│   ├── lib/
│   │   ├── app.dart               # MaterialApp.router + launch/nav routing
│   │   ├── app_router.dart        # typed go_router routes
│   │   ├── core/                  # db, providers, theme, strings, utils
│   │   ├── features/              # dashboard, running, workouts, workout_edit,
│   │   │                          # progress, steps, settings, onboarding, goals
│   │   ├── platform/              # Method/EventChannel bridge + local fallbacks
│   │   └── shared/                # Wise widgets, navigation, gallery
│   ├── android/app/src/main/kotlin/io/github/praneetx/motionfit/
│   │                              # MainActivity bridge, service, receivers,
│   │                              # NativeStore, logic, notification resources
│   ├── ios/Runner/                # AppDelegate Swift bridge, Info.plist,
│   │                              # PrivacyInfo.xcprivacy
│   ├── test/                      # unit, repository, widget, schema, golden tests
│   ├── integration_test/          # app flow + 365-day performance harness
│   ├── test_driver/               # integration driver writing performance_report.json
│   ├── tool/                      # dependency/privacy + release manifest audits
│   └── drift_schemas/             # v3 schema dump + migration test helper
├── app/                           # legacy native Android app (kept until sign-off)
├── benchmark/                     # legacy native macrobenchmark module
├── .github/workflows/             # flutter-ci, flutter-release, android-ci
├── docs/
│   ├── migration/                 # INVENTORY.md, DECISIONS.md, PARITY.md
│   ├── architecture.md
│   ├── database.md
│   ├── setup.md
│   ├── testing.md
│   ├── limitations.md
│   ├── ui-design.md
│   └── v2-spec.md / v2-plan.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── PRIVACY.md
└── README.md
```

## Data model (summary)

Five tables in a single local database (`fitness_tracker.db`), unchanged from
native schema version 3:

| Table | Purpose |
|---|---|
| `daily_steps` | one consolidated step total per calendar date, plus the raw sensor checkpoint |
| `workouts` | individual workouts, including exact Running duration/step fields |
| `fitness_goals` | the single active goal record (step goal + workout-minutes goal) |
| `app_settings` | reminder preferences, automatic tracking opt-in and onboarding state |
| `running_sessions` | at most one in-progress/paused Running session (singleton row) |

Full schema, constraints and migration notes: [docs/database.md](docs/database.md).

## Roadmap

Everything below is **PLANNED** and not implemented yet.

* PLANNED — run CI workflows on GitHub and record release sign-off.
* PLANNED — profile/release performance comparison against the native baseline on the
  reference device.
* PLANNED — physical-device validation on Android and iOS (sensor accuracy,
  notifications, foreground service/background limits, reboot, process death, OEM
  policies) and a real installed-APK native→Flutter upgrade.
* PLANNED — release signing configuration (Android keystore/Play App Signing, iOS
  certificates), Flutter screenshot refresh and store/privacy review.
* PLANNED — data export and backup (CSV/JSON) and restore.
* PLANNED — encrypted local storage.
* PLANNED — full TalkBack/VoiceOver and localisation/RTL audit.
* PLANNED — tablet and landscape layouts.
* PLANNED — remove the legacy native Android app/benchmark/CI after maintainer
  sign-off.
