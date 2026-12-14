# Parity sign-off — Motionfit native Android → Flutter + drift

**Branch:** `flutter-migration`
**Date:** 2026-12-15
**Scope:** feature, data, platform, test, privacy, performance and release parity
between the native Android app (`app/`, `benchmark/`) and the Flutter app
(`flutter/`).

## Sign-off status

**Code-level parity: PASS with documented platform differences and unrun
environment/manual gates.** Every screen, flow, database table/query, pure logic
rule, repository contract, Android service/receiver/notification contract and
platform adaptation from `docs/migration/INVENTORY.md` has a Flutter
implementation and automated coverage; the full local Dart suite, analyzer,
offline/privacy audit and Android emulator integration smoke pass. This is
**not** a store-release sign-off: release/profile performance against a native
baseline, physical-device checks, a real installed-APK upgrade and iOS
compilation/signing on macOS remain **NOT RUN** in this Windows environment (see
[Gaps and risks](#gaps-and-risks) and [Manual tasks before release](#manual-tasks-before-release)).

## Verification executed in this environment

Environment: Windows, Flutter 3.50.3 / Dart 3.14.3, Android emulator
`Medium_Phone_API_37.0` (API 37, `emulator-5554`).

| Check | Command | Result | Status |
|---|---|---|---|
| Analyzer | `flutter analyze` | `No issues found!` | **PASS** |
| Unit + widget + golden tests | `flutter test` | 210 passed, 0 failed | **PASS** |
| Dependency/privacy/manifest audit | `bash tool/audit_dependencies.sh` | Offline-only production deps, Android permissions and iOS privacy declarations OK | **PASS** |
| Release manifest audit | `bash tool/check_release_manifest.sh` | Merged release manifest has no network/location permissions | **PASS** |
| Android debug APK | `flutter build apk --debug` | APK built | **PASS** |
| Integration smoke (emulator API 37) | `flutter test integration_test/app_test.dart -d emulator-5554` | `+2: All tests passed!` (UI flow + native bridge queries) | **PASS** |
| Performance harness (debug smoke) | `flutter drive --debug --no-dds -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart` | Passed; wrote `build/performance_report.json` for 5 phases | **PASS (smoke only)** |
| Android release/profile AOT build | `flutter build apk --release --obfuscate --split-debug-info=build/symbols` / `flutter drive --profile ...` | Blocked before packaging by host Application Control policy on `gen_snapshot.exe`/`font-subset.exe` | **NOT RUN (host blocked)** |
| iOS release build / privacy manifest runtime | requires macOS/Xcode | not available on this host; validated XML and audited by script | **NOT RUN** |
| CI workflow run on GitHub | `.github/workflows/flutter-ci.yml`, `.github/workflows/flutter-release.yml` | added; not pushed/observed (commits stay local on `flutter-migration`) | **NOT RUN** |
| Representative profile/release performance vs native baseline | `flutter drive --profile ...` + native benchmark on same device | not measured; debug JIT/software-render timings are not comparable and are not used for sign-off | **NOT RUN** |

## Feature parity matrix

Status legend: **PASS** = implemented and covered by automated tests/smoke;
**PASS (platform difference)** = parity where the platform supports it, with the
difference documented and truthful in the UI; **NOT IN SCOPE** = deliberately
excluded from the native app and not added.

| Feature | Native reference (legacy `app/`) | Flutter implementation (`flutter/`) | Status | Evidence / notes |
|---|---|---|---|---|
| Today dashboard (date nav, step ring hero, log steps, workout summary, recent workouts, loading/empty/error) | `ui/screens/today/TodayScreen.kt`, `DashboardViewModel`, `DashboardRepository` | `lib/features/dashboard/**`, `lib/features/dashboard/presentation/today_screen.dart` | **PASS** | `test/features/dashboard/dashboard_repository_test.dart`, `test/widget_test.dart`, integration smoke |
| Run screen (Ready/Running/Paused/Finishing/Summary/Recovery/Error, timer, steps, cadence, permissions/status, keep-screen-on, announcements, stop confirmation) | `ui/screens/running/RunningScreen.kt`, `RunningViewModel` | `lib/features/running/**`, `lib/platform/native_running_tracker.dart`, Android `ActivityTrackingService.kt` | **PASS (Android) / PASS (platform difference on iOS)** | `test/features/running/*`, `test/widget_test.dart`; iOS runs app-open with `CMPedometer` steps and timer-only fallback (D15) |
| Workouts list (type filter, exact running metadata, delete confirm, loading/empty/error) | `ui/screens/workouts/WorkoutsScreen.kt`, `WorkoutsViewModel`, `WorkoutRepository` | `lib/features/workouts/**` | **PASS** | `test/features/workouts/workout_repository_test.dart`, widget flow tests |
| New/Edit workout (type, date picker, duration, notes, save, delete, recorded-run card, exact-seconds preservation) | `ui/screens/workouts/WorkoutEditScreen.kt`, `WorkoutEditViewModel` | `lib/features/workout_edit/**` | **PASS** | repository + widget flow tests |
| Progress (Day/Week/Month, period nav, steps hero + bar chart with goal, minutes/workouts charts, best/active days, 7-day history, empty/error) | `ui/screens/progress/ProgressScreen.kt`, `SummaryViewModel`, `SummaryRepository` | `lib/features/progress/**` | **PASS** | `test/features/progress/*`, `test/shared/design_system_test.dart` |
| Steps detail (selected date, calibration dialog with auto-aware helper, tracking status card, full history, no bottom nav) | `ui/screens/steps/StepsScreen.kt`, `StepsViewModel` | `lib/features/steps/**`, `lib/features/steps/presentation/steps_screen.dart` | **PASS** | `test/features/steps/*`, widget flow tests |
| Settings (Goals, auto-tracking truthful status, permission/battery actions, reminders/time picker/test notification, clear-all-data confirm, version/privacy footer) | `ui/screens/settings/SettingsScreen.kt`, `SettingsViewModel` | `lib/features/settings/**`, `lib/platform/*` | **PASS (platform difference on iOS)** | `test/features/settings/*`; Battery settings hidden on iOS (D4), notification settings opens app settings |
| Onboarding (welcome/privacy, goals, auto opt-in, permission note, Skip keeps values, staged finish) | `ui/screens/onboarding/OnboardingScreen.kt`, `OnboardingViewModel` | `lib/features/onboarding/**` | **PASS** | `test/features/onboarding/onboarding_screen_test.dart`, widget tests |
| Goals editor (steppers ±500/±5, validation, today progress %, save finishes/toasts) | `activities/GoalsActivity.java`, `GoalsViewModel.java`, `activity_goals.xml` | `lib/features/goals/**` | **PASS** | `test/features/goals/goal_repository_test.dart`, widget flow tests |
| Floating pill navigation (5 destinations, ink pill, lime highlight slide, autosize labels, insets) | `ui/components/FloatingNavBar.kt`, `ui/navigation/Routes.kt` | `lib/shared/widgets/floating_nav_bar.dart`, `lib/app_router.dart` | **PASS** | `test/shared/design_system_test.dart`, golden `floating_nav.png` |
| Design system (colors/type/spacing/radii tokens, cards, buttons, fields, dropdown, switch row, ring, progress bar, charts, rows, empty/section header) | `ui/theme/*`, `ui/components/*`, `res/values/*` | `lib/core/theme/**`, `lib/shared/widgets/**`, `lib/shared/gallery/design_system_gallery.dart` | **PASS** | `test/shared/design_system_test.dart`, 5 golden tests (`golden` tag) |
| Motion & reduced motion | `UiAnimations.java`, components | `lib/shared/widgets/wise_motion.dart` + widgets honoring `MediaQuery.disableAnimations` | **PASS** | widget tests; manual reduced-motion device check remains in manual matrix |
| Database v3 schema (`fitness_tracker.db`, 5 tables, indexes, `room_master_table`, `user_version = 3`, defaults) | `database/*`, Room `schemas/.../3.json` | `lib/core/db/**`, Android `data/NativeStore.kt` | **PASS** | `test/core/db/schema_test.dart`, `test/core/db/room_v3_compatibility_test.dart` against real Room v3 fixture |
| Migrations / in-place upgrade | Room 2→3, v1 fixture | drift opens native v3 unchanged; fresh installs write Room-compatible v3; `onUpgrade` rejects unknown versions | **PASS (v3 contract)** | Native v1 was never released (INVENTORY §3.5); future schema changes start at v4 with drift migration + generated schema tests |
| Step-count engine (checkpoint/delta, calibration, day rollover, reboot/decrease, source values, conflict retry) | `logic/StepCountEngine.kt`, `StepsRepository.kt` | `lib/features/steps/domain/step_count_engine.dart`, `lib/features/steps/data/steps_repository.dart` | **PASS** | `test/features/steps/step_count_engine_test.dart`, `steps_repository_test.dart` |
| Cadence tracker (30 s window, validity thresholds, reset/decay) | `logic/CadenceTracker.kt` | `lib/features/running/domain/cadence_tracker.dart` | **PASS** | `test/features/running/cadence_tracker_test.dart` |
| Running clock/controller (monotonic timer, pause/resume, boot recovery, command validation, snapshots) | `logic/RunningSessionClock.kt`, `RunningSessionController.kt` | `lib/features/running/domain/**` | **PASS** | `test/features/running/running_session_clock_test.dart`, `running_session_controller_test.dart` |
| Tracking mode resolver + truthful status (`OFF/ACTIVE/APP_OPEN_ONLY/UNAVAILABLE`) | `logic/TrackingModeResolver.kt`, `ActivityTrackingService.getEffectiveStatus` | `lib/features/settings/domain/tracking_mode_resolver.dart`, `lib/platform/**` | **PASS** | `test/features/settings/tracking_mode_resolver_test.dart`, `test/platform/native_platform_test.dart` |
| Activity summary & goal progress calculations | `logic/ActivitySummaryCalculator.kt`, `GoalProgressCalculator.kt` | `lib/features/progress/domain/**` | **PASS** | `test/features/progress/activity_summary_calculator_test.dart`, `goal_progress_calculator_test.dart` |
| Duration rounding, dates, formatting, validation, result types | `logic/WorkoutDuration.kt`, `utils/*` | `lib/features/running/domain/workout_duration.dart`, `lib/core/utils/**` | **PASS** | `test/core/utils/*`, `test/features/running/workout_duration_test.dart` |
| Repositories, settings, goals, workouts, running finish transaction, clear-all-data, error/result semantics | `repositories/*` | `lib/features/*/data/**`, `lib/features/settings/data/data_reset_repository.dart` | **PASS** | repository tests (drift in-memory) mirror native unit/instrumented coverage |
| Android tracking service, receivers, notifications, channels/IDs/actions/extras, `tracking_status` prefs, foreground callbacks | `services/*`, `AndroidManifest.xml`, `MotionfitApplication.java` | `flutter/android/app/src/main/kotlin/io/github/praneetx/motionfit/**` | **PASS (bridge smoke) / manual device checks NOT RUN** | `integration_test/app_test.dart` native queries passed on API 37 emulator; `test/platform/native_platform_test.dart`; real notification/FGS/reboot/OEM/sensor checks remain manual |
| iOS tracking (CMPedometer steps, local notifications, permission/settings flows, idle timer, DB path, privacy manifest) | — (no native iOS app) | `flutter/ios/Runner/AppDelegate.swift`, `PrivacyInfo.xcprivacy`, `Info.plist`, `lib/platform/pedometer` integration in `native_running_tracker.dart` | **PASS (platform difference)** | App-open steps only (D15); no background service/HealthKit/location; Swift compile and on-device checks **NOT RUN** on Windows |
| Benchmarks & performance | `benchmark/` (native benchmark module; baseline not measured) | `integration_test/performance_test.dart`, `test_driver/integration_test.dart`, `flutter/build/performance_report.json` harness | **HARNESS PASS; BASELINE NOT RUN** | Debug smoke executed; profile/release + native baseline on same reference device required before final performance sign-off (D19, D48) |
| Tests (logic, repositories, UI, accessibility/layout, integration, schema, goldens) | `app/src/test`, `app/src/androidTest`, legacy instrumented suites (historical) | `flutter/test/**`, `flutter/integration_test/**`, `flutter/test_driver/integration_test.dart` | **PASS (local suites)** | 210 Dart tests pass; 2 integration tests pass on emulator API 37; golden tests run on generation host; iOS compilation not run locally |
| CI (Linux analyze/test/Android build; macOS iOS build; release artifacts) | `.github/workflows/android-ci.yml` (legacy retained) | `.github/workflows/flutter-ci.yml`, `.github/workflows/flutter-release.yml` | **ADDED; NOT YET OBSERVED ON GITHUB** | Per ground rules commits stay local on `flutter-migration`; no remote push performed |
| Privacy/offline guarantees | Manifest permissions, `PRIVACY.md` | Release manifest audit, transitive dependency audit, `PrivacyInfo.xcprivacy`, `Info.plist` audit, updated `PRIVACY.md` | **PASS (local audits)** | No `INTERNET`, network/analytics/crash/ads packages, or location permissions in release; iOS declares no tracking/collected data |

### Deliberately out of scope (unchanged from native)

GPS/location, routes, distance, pace, calories, heart rate, sleep, accounts,
cloud sync, export/import, dark mode, dynamic colour, Wear OS/widgets, HealthKit
and Health Connect (D8). No such feature was added.

## Platform differences (intentional, truthful)

1. **iOS background tracking (D15):** iOS has no always-on hardware step-counter
   foreground-service equivalent. `CMPedometer` steps and local notifications work
   while the app/session is active; Settings/Steps show the truthful status and
   never claim background active tracking. No `UIBackgroundModes`, location keys
   or HealthKit usage are present.
2. **iOS battery settings (D4):** the Android-only battery-optimisation action is
   hidden on iOS; notification settings opens the iOS app settings page.
3. **Health platforms (D8):** HealthKit / Health Connect are not added because the
   native app has no such integration; adding them would introduce new
   permissions/data types.
4. **Legacy database migration:** drift targets the existing Room v3 format and
   preserves `room_master_table`/`user_version = 3`; the unreleased v1→v2 path is
   not ported. Unknown schema versions fail explicitly instead of destroying data.
5. **Icons:** Flutter uses equivalent Material glyphs from `material_ui` rather
   than copying Android vector drawables.
6. **Release signing:** Android release currently uses the template debug signing
   config; no keystore is committed. iOS release artifacts are unsigned until
   signing credentials are supplied in CI/secrets.

## Gaps and risks

| Area | Gap / risk | Impact | Mitigation / next step |
|---|---|---|---|
| Performance sign-off | Representative profile/release timing vs native baseline not measured; local AOT blocked by Windows Application Control | Cannot prove the INVENTORY §9 margins yet | Run `flutter drive --profile` and native benchmark on the same reference device (D19); compare startup/transitions/scroll/interaction/RSS; attach results to this document |
| Release build verification | Local release APK/R8 and iOS build not executed on trusted host | R8/resource-shrinking or Swift issues could surface on CI | Let `flutter-ci.yml` `android-release` and `ios` jobs run on GitHub Actions; verify release manifest, symbols upload and no-codesign iOS build |
| Release signing | Debug key on Android; no iOS signing | Artifacts are not store-ready | Configure keystore/Play App Signing and iOS certificates/provisioning outside the repo; keep secrets in CI secrets |
| Installed-APK in-place upgrade | Room v3 fixture test passes, but a real native 2.0.0 → Flutter 2.0.0+3 install upgrade was not performed on a device | Upgrade edge cases (signing, same package path, service/prefs continuity) unverified | Install native 2.0.0 on a device, seed data, install Flutter APK with same key/package, verify rows/prefs/notifications/reminder |
| Physical device behaviour | Real step sensor, cadence, notifications, foreground service, reboot, process death, OEM battery policies, iOS CMPedometer/notifications not run | Real-world sensor/OEM/permission behavior unverified | Execute the manual matrix in `docs/testing.md` on Android + iOS hardware |
| Platform build/runtime | iOS compile/run not possible on Windows; only XML/plist audit done | Swift compiler or iOS runtime issue could appear on CI/device | Run macOS CI `ios` job and an iOS simulator/device smoke test |
| Legacy native code | `app/`, `benchmark/` and native CI retained intentionally (D1) until maintainer sign-off | Two implementations coexist | After sign-off, remove legacy native app/benchmark/CI in a separate maintainer-approved change; keep `flutter/` as source of truth |
| Docs/screenshots | `docs/screenshots/` are native 2.0.0 captures; some legacy docs describe native internals | Reader confusion | README/docs updated in Phase 7 to describe both; recapture Flutter screenshots when preparing a release |
| Store/privacy | `PRIVACY.md` draft not legally reviewed; no store listing/data-safety form | Store submission blocked | Legal/privacy review, store data-safety declarations, screenshots and listing copy |

## Manual tasks before release

1. **CI:** push `flutter-migration` (or merge) and run `Flutter CI`; confirm
   `analyze`, `flutter test --exclude-tags golden`, debug APK, release APK with
   `--obfuscate --split-debug-info`, manifest check, symbols artifact and
   `flutter build ios --release --no-codesign` all pass. Run `Flutter Release
   Artifacts` via `workflow_dispatch` or a `v*` tag to collect APK/AAB/unsigned
   iOS artifacts.
2. **Performance:** on the D19 reference device (API 36/1080×2400/60 Hz emulator +
   mid-range phone), record native 2.0.0 baseline first, then profile/release
   Flutter metrics for cold start, Today↔Workouts/Progress/Run, scroll and RSS
   with the 365-day profile; compare against INVENTORY §9 margins.
3. **Upgrade test:** install native 2.0.0 over a seeded profile, upgrade in place
   to Flutter `2.0.0+3`; verify onboarding/settings/reminders/tracking status,
   all five tables, running session recovery and notifications.
4. **Physical device matrix:** Android sensor accuracy, permission grant/deny,
   notification channel blocking, FGS/background/screen-off, process death,
   reboot, OEM battery policy; iOS CMPedometer permission/steps, local
   notifications, app-open-only status and background limits.
5. **Accessibility/layout:** TalkBack/VoiceOver, 1.3× font scale at 360dp,
   landscape/tablet sanity, reduced motion, RTL/localisation decision.
6. **Release signing:** configure Android keystore/release signing and iOS
   signing/export options outside the repository; re-run release workflow.
7. **Docs/store:** recapture screenshots from the Flutter build, legally review
   `PRIVACY.md`, complete store data-safety/listing forms, and (after separate
   approval) remove legacy native code.

## Evidence index

- Migration decisions: [`docs/migration/DECISIONS.md`](DECISIONS.md)
- Native inventory and performance margins: [`docs/migration/INVENTORY.md`](INVENTORY.md)
- Flutter tests: `flutter/test/` (logic, repository, widget, schema, golden)
- Integration/perf tests: `flutter/integration_test/app_test.dart`,
  `flutter/integration_test/performance_test.dart`, `flutter/test_driver/integration_test.dart`
- Privacy/manifest audits: `flutter/tool/audit_dependencies.sh`,
  `flutter/tool/check_release_manifest.sh`
- CI workflows: `.github/workflows/flutter-ci.yml`, `.github/workflows/flutter-release.yml`
- Updated docs: `README.md`, `docs/architecture.md`, `docs/setup.md`,
  `docs/testing.md`, `docs/limitations.md`, `docs/ui-design.md`,
  `docs/database.md`, `CONTRIBUTING.md`, `PRIVACY.md`, `CHANGELOG.md`
