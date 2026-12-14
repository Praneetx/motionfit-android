# Migration decisions — Motionfit native Android → Flutter + drift

**Branch:** `flutter-migration`
**Status:** living document; updated at the end of every phase.

The task brief said: do not invent requirements, list ambiguity under Open
questions and continue with the safest assumption. The maintainer then asked to
complete all phases without pausing for confirmation, so every open question in
`docs/migration/INVENTORY.md` §10 is resolved below with the safest assumption.

## Decision log

| ID | Phase | Decision | Rationale / consequences |
|---|---|---|---|
| D1 | 1 | Flutter app lives in `flutter/`; native `app/`, `benchmark/`, Gradle files and native CI stay untouched on this branch until Phase 7 sign-off. | Keeps the shipped native app intact and reviewable; both apps can be built side by side. Legacy removal is deferred to a separate maintainer-approved change. |
| D2 | 1 | Android application ID stays `io.github.praneetx.motionfit`; iOS bundle ID is `io.github.praneetx.motionfit`. Version becomes `2.0.0+3` (`versionCode 3` > native `2`). | In-place upgrade over native 2.0.0 with the same signing key; same identifier means the existing `fitness_tracker.db` is found at the same path. |
| D3 | 1 | iOS deployment target: **iOS 15.0**. | Flutter 3.50 template minimum; `CMPedometer`, `UNUserNotificationCenter` and Swift concurrency are all available. Raising it avoids back-compat shims for no parity gain. |
| D4 | 1 | iOS hides Android-only "Battery settings" action; notification settings opens the iOS app settings page. | There is no per-app battery optimization or notification-channel settings screen on iOS. |
| D5 | 1 | Material UI comes from `package:material_ui/material_ui.dart` (`material_ui` 1.x). | Flutter 3.50 deprecated `package:flutter/material.dart`; the new template already depends on `material_ui`. |
| D6 | 1 | Riverpod 3.5 with codegen (`riverpod_annotation` + `riverpod_generator`) and Freezed 4 for immutable state. `riverpod_lint`/`custom_lint` are not used. | `custom_lint 0.8.1` depends on analyzer `^8.0.0`, while `freezed 4.0.3` requires analyzer `^14.0.0`; they cannot be resolved together. `flutter analyze` with `flutter_lints` still covers the whole project. |
| D7 | 1 | No network, analytics, crash-reporting or ads packages. CI inspects the merged **release** manifest for `INTERNET` and location permissions and audits direct dependencies. | Preserves the privacy contract of the native app. Debug/profile manifests still carry `INTERNET` from Flutter's tooling for hot reload; release does not. |
| D8 | 1 | HealthKit / Health Connect are **not** added in the migration. | The native app has no health-platform integration. Adding it would request new permissions and data types, contrary to minimal privacy surface. Recorded as a parity gap / future opt-in in `PARITY.md`; can be added read-only first. |
| D9 | 1 | `tracking_status` SharedPreferences is preserved (same file/key `start_result`): read once at startup if present, else `NOT_ATTEMPTED`. | Matches native behaviour across upgrades without resetting the truthful status. |
| D10 | 1 | Keep Android notification channel IDs (`activity_reminders`, `automatic_step_tracking`), notification IDs (`1001`, `1002`), actions and intent extras (`OPEN_RUN`, `CONFIRM_STOP`, `OPEN_WORKOUTS`, `OPEN_PROGRESS`, `OPEN_WORKOUT`) unchanged. | Notification actions and alarms created by native 2.0.0 keep working after the upgrade. |
| D11 | 1 | Database: same file `fitness_tracker.db`, exact Android path from `Context.getDatabasePath`; drift `schemaVersion = 3`; Room's `room_master_table` row preserved on fresh create; SQLite `user_version` left at 3. | Opening a native v3 database must not alter its schema version or identity. Future schema changes start at version 4 with a drift migration + schema test. |
| D12 | 1 | SQLite driver: `drift_flutter 0.3.1` + `sqlite3 3.x` native assets. `sqlite3_flutter_libs` is EOL and is not added directly. | Current drift setup per drift.simonbinder.eu; bundles SQLite without an EOL dependency. |
| D13 | 1 | Platform bridge: one MethodChannel `io.github.praneetx.motionfit/platform` and one EventChannel `io.github.praneetx.motionfit/events` for permissions, tracking status, running control, reminders, settings links and DB path. | Fewer moving parts than Pigeon and mirrors the existing service/receiver contracts without codegen in Kotlin/Swift. Payloads are plain maps validated in Dart. |
| D14 | 1 | Localisation stays English-only (`strings`-equivalent constants), formatting via `intl` with `Locale.US` for percentages/numbers like native (`Locale.US` for percent, grouped digits for counts). | Native app ships only `values/strings.xml` (English). Adding `flutter_localizations` would add unused locale machinery. |
| D15 | 1 | iOS background tracking scope: `CMPedometer` historical + live queries while the app/session is active, local notifications for timer/reminders; background step counting is not always-on. | iOS has no always-on hardware step-counter foreground service equivalent. Documented as "app-open only"-class behaviour in `PARITY.md` and Settings copy stays truthful (Unavailable / App-open only). |
| D16 | 1 | Info.plist adds only `NSMotionUsageDescription` (and an optional `UIBackgroundModes` only if a real background mode is implemented). No location keys. | No GPS/distance/pace/calories; requesting motion only is the minimum needed for `CMPedometer`. |
| D17 | 1 | CI: new `.github/workflows/flutter-ci.yml` runs analyze + tests + Android debug/release builds + iOS no-codesign build; existing `android-ci.yml` remains for native. | Both codebases stay green during migration; release workflow added in Phase 7. |
| D18 | 1 | "Clear all local data" keeps native semantics: delete daily steps, workouts, running session, reset goals to defaults (8000/30/now), reset all five settings keys to defaults (including `onboarding_completed=false`), cancel reminders, stop tracking service, delete `tracking_status` prefs. | Exact behavioural parity; onboarding is shown again after clearing. |
| D19 | 1 | Reference performance device is the Android emulator API 36, 1080×2400 60 Hz for automated checks, plus manual mid-range hardware; iOS build only on CI macOS (no local iOS toolchain on Windows). | Hosted runners have no device/emulator; "compiled" is never reported as "passed". |
| D20 | 1 | Legacy docs (`README`, `docs/architecture.md`, `CONTRIBUTING.md`, `docs/ui-design.md`) are updated in Phase 7; during migration all new notes live under `docs/migration/`. | Avoids churn while both apps coexist. |
| D21 | 2 | drift DAOs use raw SQL with the exact Room v3 table, column and index names (index names preserved) and typed `Variable` bindings. Row mappings mirror the native `toModel`/`toEntity` mappers, including trimming workout type/notes and dropping blank notes. | Guarantees the generated drift schema matches the Room v3 schema byte-for-byte in structure and keeps SQL semantics identical for conditional step writes. |
| D22 | 2 | Schema artifacts committed: `flutter/drift_schemas/drift_schema_v3.json` (drift dump) and `flutter/test/generated_migrations/` (drift schema test helper). Tests verify the drift schema matches the dump, and `flutter/test/core/db/room_v3_compatibility_test.dart` opens a committed Room-created database fixture (`flutter/test/fixtures/room_v3_fitness_tracker.db`, un-ignored in `.gitignore`) to prove data, `user_version = 3` and the `room_master_table` hash survive. | Locks the v3 contract and gives v4+ a ready migration-test harness. Fixture is reproducible via `flutter/tool/generate_room_v3_fixture.py` from the native `3.json`. |
| D23 | 2 | `MotionfitDatabase` creates the five tables + indexes, writes `room_master_table` (42, native identity hash) and seeds the default goal/settings with `INSERT OR IGNORE` for fresh installs only; `onUpgrade` throws an explicit unsupported-version error because only v3 exists in the field. | Fresh installs look identical to Room-created files; existing files are never rewritten on open. Future schema changes must add version 4 and a migration. |
| D24 | 2 | Repository ports keep the native public contract: exact validation and error strings, "best-effort" vs strict (`load*Result`, `getDaySummary` vs `loadDaySummary`) split, transactional Running finish rollback, and step checkpoint conflict retries. Dart async methods return `Future<OperationResult>` / `Future<LoadResult<T>>`; `WorkoutRepository.insert` reports the generated id through an optional `onInserted` callback and `StepsRepository` exposes `applySensorReadingFrom` / `calibrateFrom` for stale snapshots. | Keeps UI-facing behaviour and error copy identical to native; `Workout`/`DailySteps` are immutable in Dart. |
| D25 | 2 | On Windows hosts where Application Control blocks `gen_snapshot.exe`, run codegen locally with `dart run build_runner build --force-jit`; Linux/macOS CI keeps the default AOT builder. Generated files are committed so CI does not run build_runner. | Purely a local tooling workaround; no project or CI behaviour change. |
| D26 | 3 | Design system lives in `flutter/lib/core/theme/` (`WiseColors`, `WiseDimens`, `WiseType`, `WiseTokens` ThemeExtension, `motionfitTheme()`) and `flutter/lib/shared/widgets/` (cards, buttons, fields/dropdown, switch row, section header, empty state, progress bar, step ring, charts, history/workout rows, floating nav). Shared widget strings are centralised in `flutter/lib/core/strings.dart` verbatim from `strings.xml`. | Mirrors the native `ui/theme` + `ui/components` tokens and component contracts (48dp targets, semantics, animated progress/ring/nav, reduced-motion support via `MediaQuery.disableAnimations`). Light theme only, elevation via surface contrast, no shadows. |
| D27 | 3 | Golden tests for the design system live in `flutter/test/shared/design_system_golden_test.dart`, tagged `golden` (`flutter/dart_test.yaml`), with PNGs under `flutter/test/shared/goldens/`; bundled Inter fonts are loaded via `FontLoader`. CI runs `flutter test --exclude-tags golden` because golden rasterisation is platform-specific and goldens are generated locally on Windows. | Keeps widget-behaviour tests portable across Windows/Linux while goldens guard visual regressions on the host they were generated on. The gallery screen (`lib/shared/gallery/design_system_gallery.dart`) doubles as a widgetbook and golden target. |
| D28 | 4 | Navigation uses go_router typed routes with a `StatefulShellRoute` of four branches (Today `/`, Workouts `/workouts`, Progress `/progress`, Settings `/settings`) inside `AppTabShell`; Run `/run`, Steps `/steps/:dateIso`, Goals `/goals`, Onboarding `/onboarding` and Workout edit `/workout` are top-level routes pushed above the shell. Branch routes do not carry their own `@TypedGoRoute` annotation. | Floating navigation overlays tab screens only, while focused tasks are full-screen; annotating branch routes twice produces duplicate-route codegen warnings. |
| D29 | 4 | Navigation helpers notify `navReturnProvider.notifyReturned()` after pushes pop, tab switches and pop-or-go so tab screens reload, approximating native `ON_RESUME`; Steps "Manage tracking" switches to the Settings branch (`go('/settings')`). | Keeps the single-activity navigation feel and avoids stacking a second Settings instance. |
| D30 | 4 | Riverpod 3 codegen controllers, one per feature, with immutable freezed state, request-id guards and `ref.mounted` checks; the dependency graph lives in `lib/core/providers.dart`; platform capabilities sit behind `PlatformServices`, `RunningTracker` and `StepCounterSource` with local fallbacks until Phase 5. | Keeps every screen functional and testable offline before native channels land and isolates platform binding. |
| D31 | 4 | Running mirrors the native state machine in `RunningController`: the tracker owns clock/sensor/finish transaction, the controller exposes `RunningFeedback` outcomes and confirmation flags, the screen opens dialogs via `ref.listen` + post-frame callbacks and announces status transitions, and keep-screen-on goes through `PlatformServices.setKeepScreenOn`. | Preserves single-flight, terminal-guard and exactly-once finish semantics and is testable without platform channels. |
| D32 | 4 | Onboarding is one screen with goal and automatic-counting fields; `finish()` returns a staged `OnboardingOutcome` (goal → auto → onboarding) so each failure toasts with native copy; the permission flow runs after finish/skip only when automatic counting was chosen. | Mirrors the native staged flow without extra flows/events while keeping error copy identical. |
| D33 | 4 | Transient messages use a single root-overlay toast (auto-dismiss 3.5 s / 6 s, ignores pointer events) instead of `SnackBar`; accessibility announcements use `SemanticsService.sendAnnouncement`. | A multi-Scaffold `StatefulShellRoute` renders `SnackBar` in every registered Scaffold, which caused duplicate Hero tags during route transitions and covered the floating navigation; the overlay matches the app-wide native toast and survives navigation. |
| D34 | 4 | `PlatformServices.openNotificationSettings()` and `openBatterySettings()` return `Future<bool>` (opened), and `setKeepScreenOn(bool)` is part of the interface; `LocalPlatformServices` is the optimistic/no-op fallback. | Needed for Settings/Running failure toasts and Run keep-screen-on parity; Phase 5 maps these to native results. |
| D35 | 4 | Today triggers onboarding at most once per screen instance (`_onboardingRequested` guard). | Prevents repeated pushes while the dashboard reloads with `onboarding_completed` still false after returning from onboarding. |
| D36 | 4 | `AppStrings.runningStopSteps(String steps)` receives `FormatUtils.intText`-formatted step counts so English copy stays `"<steps> steps"` verbatim. | Matches native `%1$s steps` formatting with grouped digits. |
| D37 | 4 | App root is `MotionfitApp` (`ConsumerWidget`) using `MaterialApp.router(routerConfig: ref.watch(routerProvider))`; the router is disposed with its provider container. | Enables typed navigation and test overrides; no networking/analytics/crash/ads packages were added. |
| D38 | 5 | The Android Kotlin tracking service, receivers, notification helper, pure logic and models live in `flutter/android/app/src/main/kotlin/io/github/praneetx/motionfit/`; Hilt/Room are replaced by a self-contained `NativeStore` (SQLite, same v3 tables/indexes/`room_master_table`, `busy_timeout`) plus repository adapters with the native contracts. | The service/receivers run outside the Flutter isolate and must keep working without Hilt. The existing file schema/version is never altered on open, so native installs upgrade in place. |
| D39 | 5 | Android `MainActivity` implements the single `/platform` MethodChannel (`getDatabasePath`, tracking status/refresh/stop/permissions, notifications, reminders, settings links, keep-screen-on and `running*` commands) and `/events` EventChannel (`tracking`, `steps`, `running` snapshots, `navigation` from legacy extras). Navigation events map to go_router locations in `MotionfitApp` (`/run?confirmStop=true`, `/workouts`, `/progress`, `/workout?workoutId=`). | Preserves native notification actions/intent extras (D10) and gives Dart one subscription-based bridge; legacy `MainActivity` extras are read on launch and `onNewIntent`. |
| D40 | 5 | `MainActivity` binds `ActivityTrackingService` with `BIND_AUTO_CREATE` and queues Running commands until connected; `ActivityTrackingService.currentRunningSnapshot` gives a truthful fallback snapshot when no instance is bound. Permission callbacks refresh tracking before answering. | Matches native `RunningViewModel` service binding while keeping the Flutter host thin; running starts still call `startForeground`-backed keep-alive inside the service. |
| D41 | 5 | Dart selects native services through `nativePlatformEnabledProvider`, overridden only in `main()` on Android/iOS; tests and desktop previews keep `LocalPlatformServices`/`LocalRunningTracker`. Android uses `NativeRunningTracker`; iOS uses `LocalRunningTracker` with `PedometerStepSource` (CMPedometer steps today) and `NativePlatformServices` resolves tracking mode locally against settings (app-open-only per D15) and calibrates through `StepsRepository`. | Keeps every existing widget/unit test hermetic and satisfies D15: iOS never claims background active tracking. |
| D42 | 5 | iOS bridge lives in `ios/Runner/AppDelegate.swift` (`PlatformBridge` on `engineBridge.applicationRegistrar.messenger()`): CoreMotion authorization/steps, `UNUserNotificationCenter` permissions/reminder calendar trigger/test notification, app settings link, idle timer, Application Support DB path; Info.plist adds only `NSMotionUsageDescription`. | No location APIs, no background modes and no extra privacy keys (D16). Foreground test notifications display via `UNUserNotificationCenterDelegate`. |
| D43 | 5 | Settings hides `settings_battery` when the theme platform is iOS (D4); Today and Steps subscribe to a new `stepsChanges` platform event so external native-SQLite step writes refresh the UI. | Keeps platform-specific actions truthful and avoids stale dashboard/step values while the service writes through its own connection. |
| D44 | 5 | Flutter Android module compiles against `compileSdk 37`, `minSdk 26`, `targetSdk 36` with `androidx.core:core-ktx:1.19.1`, matching the native app. Notification drawables use a minimal `colors.xml` (`ink`, `canvas`) copied in value from the native palette. | `core-ktx 1.19.x` requires compileSdk 37 and the native app already ships the same API range; a minSdk 26/targetSdk 36 parity keeps upgrade and behavior equivalence. |
| D45 | 6 | Android release keeps the template debug signing config (no keystore added to the repo) and explicitly enables R8 `isMinifyEnabled`/`isShrinkResources`; `android/app/proguard-rules.pro` keeps the manifest components/bridge (`io.github.praneetx.motionfit.**`) and annotations. `tool/check_release_manifest.sh` audits every merged release manifest for network/location permissions. | Release signing and keystores remain a maintainer manual task; the Flutter Gradle plugin already enables minify/shrink for release, explicit flags make it non-silent and app rules keep framework-instantiated classes intact. |
| D46 | 6 | iOS app privacy is declared in `ios/Runner/PrivacyInfo.xcprivacy` (added to Runner target resources): no tracking, no tracking domains, no collected data, and required-reason API categories for file timestamp (`C617.1`), system boot time (`35F9.1`), disk space (`E174.1`) and user defaults (`CA92.1`). `Info.plist` keeps only `NSMotionUsageDescription`; `tool/audit_dependencies.sh` now audits transitive production packages (`dart pub deps --no-dev`), Android main-manifest permissions and both iOS privacy files. | Matches the offline-only privacy contract without adding HealthKit/location/background modes (D8, D15, D16). |
| D47 | 6 | `MotionfitApp` routes launch/navigation requests immediately when the scheduler is idle and via a post-frame callback otherwise; regression tests cover launch routing and `/events` stream parsing. | `addPostFrameCallback` does not schedule a frame, so launch navigation delivered while idle could sit unprocessed until unrelated UI activity. |
| D48 | 6 | Integration tests: `integration_test/app_test.dart` runs a deterministic full UI flow plus a native platform-channel smoke test; `integration_test/performance_test.dart` seeds 365 days × 2 workouts/day and measures startup/Today→Workouts→Progress→Today→Run via `IntegrationTestWidgetsFlutterBinding.watchPerformance`, with `test_driver/integration_test.dart` writing `performance_report.json`. Debug smoke passes on emulator `Medium_Phone_API_37.0`; profile/release AOT (`gen_snapshot.exe`) is blocked on this Windows host by Application Control, so representative profile/release numbers and the native baseline must be recorded on the reference device/CI (D19). | No fabricated comparison numbers: `flutter drive --debug --no-dds` produced JIT/software-emulator timings only and is treated as a functional smoke check. |
| D49 | 6 | CI `android-release` builds with `--obfuscate --split-debug-info=build/symbols` and uploads the symbols artifact (`if-no-files-found: error`). `NativeStore` applies `PRAGMA busy_timeout = 5000` through `rawQuery(...).use { it.moveToFirst() }` instead of `execSQL` (Android rejects row-returning pragmas via `execSQL`). | Makes release crashes symbolizable in CI and removes a runtime SQLite warning found during integration testing. |
| D50 | 7 | Added `.github/workflows/flutter-release.yml` (manual dispatch or `v*` tag) producing Android release APK/AAB with separate split-debug symbol dirs plus an unsigned iOS `Runner.app` zip; docs updated to describe the Flutter app as current with the legacy native Android app retained until sign-off; `docs/migration/PARITY.md` records the parity matrix, gaps and manual release tasks. | Produces downloadable release artifacts without storing signing secrets in the repo; signing remains a maintainer task. Local commits stay on `flutter-migration` (no push), so both workflows are marked "not yet observed on GitHub". |

## Phase 6 implementation notes

- **Privacy / dependency audit:** `bash tool/audit_dependencies.sh` passes:
  no banned direct or transitive production packages, Android main manifest has
  no `INTERNET`/network/location permissions, `PrivacyInfo.xcprivacy` declares
  no tracking/collection with reason codes, and `Info.plist` has only
  `NSMotionUsageDescription` (no location/user-tracking/health/background modes).
- **Release hardening:** explicit R8 shrink flags + `proguard-rules.pro`;
  `bash tool/check_release_manifest.sh` passes on the generated merged release
  manifests (only activity-recognition, foreground-service, POST_NOTIFICATIONS,
  boot-completed and internal signature permissions). Local release/profile AOT
  builds fail before packaging because Windows Application Control blocks
  `gen_snapshot.exe`/`font-subset.exe`; this is a host policy restriction, not
  a project error. Release APK verification is covered by the Linux CI job.
- **iOS:** `PrivacyInfo.xcprivacy` added to `project.pbxproj` resources and
  validated as XML; iOS compilation still requires macOS CI.
- **Bug fixes found by Phase 6 testing:** launch/navigation events are now
  routed even when the Flutter scheduler is idle (D47); Android `NativeStore`
  now applies `busy_timeout` via `rawQuery` (D49).
- **Tests:** widget tests for launch routing, `/events` stream parsing
  (`launchRequests`, `stepsChanges`, `runningSnapshots`) and iOS battery-action
  visibility added; total unit/widget/widget-golden suite = 210 passing on this
  host. `flutter analyze` clean.
- **Integration smoke (emulator `Medium_Phone_API_37.0`, API 37):**
  `flutter test integration_test/app_test.dart -d emulator-5554` passes
  (`+2: All tests passed!`), covering onboarding/tabs/workout creation/run flow
  and native MethodChannel queries (`getDatabasePath`, tracking status,
  notifications enabled).
- **Performance harness:** `flutter drive --debug --no-dds -d emulator-5554
  --driver=test_driver/integration_test.dart
  --target=integration_test/performance_test.dart` passes and writes
  `flutter/build/performance_report.json` with all five phase reports
  (`startup_365_day_profile`, `today_to_workouts`, `workouts_to_progress`,
  `progress_to_today`, `today_to_run`). Debug JIT + software-rendered emulator
  timings are not comparable to native release and are not used for sign-off.
  Required manual/CI step: capture `--profile` (or release) metrics on the D19
  reference device, then compare against the native baseline thresholds in
  `INVENTORY.md` §9.

## Phase 3 implementation notes

- Theme tokens mirror `colors.xml` / `WiseColors` / `WiseDimens` / `WiseType`
  exactly; `WiseTokens` is registered in `ThemeData.extensions`.
- Icons use the equivalent Material glyphs from `material_ui` instead of
  copying Android vector drawables; the native vectors are themselves Material
  icons.
- Shared widgets: `WiseCard`/`StatCard`, `WiseButton` (+ primary/secondary/
  tertiary/destructive aliases) with press-scale 0.97/90ms, `WiseTextField`,
  `WiseDropdownField`, `WiseSwitchRow`, `SectionHeader`, `EmptyState`,
  `GoalProgressBar` (600ms), `StepRing` (800ms, decorative to semantics),
  `WiseBarChart`/`WiseLineChart`, `StepHistoryRow`, `WorkoutRow`,
  `FloatingNavBar` (220ms highlight slide) + `TopDestination`.
- Gallery: `DesignSystemGalleryScreen`/`DesignSystemGalleryApp`; goldens for
  ring, nav, rows, charts and the first showcase viewport.
- 23 behaviour tests + 5 golden tests added; full suite = 192 tests passing.

## Phase 7 implementation notes

- `docs/migration/PARITY.md` contains the feature/verification matrix,
  intentional platform differences (iOS app-open steps, no HealthKit/Health
  Connect, hidden iOS battery action, legacy v1→v2 not ported), gaps/risks,
  manual release tasks and evidence index. Sign-off status: code-level parity
  passes; release/profile performance vs native baseline, macOS/iOS build,
  physical-device checks, real installed-APK upgrade and release signing remain
  **NOT RUN** and documented as manual gates.
- `.github/workflows/flutter-release.yml` builds release APK + AAB with split
  debug symbols (separate symbol directories per artifact) and archives an
  unsigned iOS `Runner.app`; it does not publish to any store and contains no
  signing secrets.
- Legacy docs updated in place: `README.md`, `CHANGELOG.md` (new),
  `docs/architecture.md`, `docs/setup.md`, `docs/testing.md`,
  `docs/limitations.md`, `docs/database.md`, `docs/ui-design.md`,
  `CONTRIBUTING.md`, `PRIVACY.md` (now covers iOS permissions/privacy manifest
  and shared Android/iOS storage behavior). The original native app/benchmark
  code and `android-ci.yml` are retained, as required by D1.
- No source code changed in Phase 7; only docs, parity report and the release
  workflow were added/updated.

## Open questions — adopted assumptions (from INVENTORY §10)

1. Application ID kept (`io.github.praneetx.motionfit`) → D2.
2. Flutter in `flutter/`, native code kept → D1.
3. Schema stays at `user_version = 3`, `room_master_table` preserved, no
   migration shipped for existing files → D11. A drift migration framework and
   schema dump are still added so version 4+ is ready.
4. `tracking_status` prefs preserved → D9.
5. iOS background limits documented; `CMPedometer` while active → D15.
6. HealthKit / Health Connect not added → D8.
7. Only motion usage description and notification text on iOS → D16.
8. Intent extras unchanged → D10.
9. Notification IDs/channels/actions unchanged → D10.
10. iOS battery action hidden, notification settings opens app settings → D4.
11. Clear-all-data semantics unchanged → D18.
12. Docs updated in Phase 7 → D20.
13. Reference device: emulator API 36 + manual mid-range → D19.
14. iOS 15.0 minimum → D3.
15. Commits stay local on `flutter-migration`; nothing is pushed to `main` or
    any remote as part of this migration.

## Phase 2 implementation notes

- Data layer lives under `flutter/lib/core/db/` and `flutter/lib/features/<feature>/{domain,data}/`.
- Pure logic/util ports are covered by 95 Dart tests mirroring the 95 native
  JUnit tests (step engine, cadence tracker, running clock/controller,
  activity/goal calculators, workout duration, tracking mode resolver,
  date/format/validation utils, load/operation results).
- Repository tests run against in-memory drift databases; the Room v3 fixture
  test runs against a real file copy to verify in-place upgrade compatibility.


## Phase 4 implementation notes

- `lib/app_router.dart` defines the typed `StatefulShellRoute` (four branches)
  plus top-level Run/Steps/Goals/Onboarding/WorkoutEdit routes; `lib/app.dart`
  uses `MaterialApp.router`; `lib/core/providers.dart` is the dependency graph.
- Presentation layers live under `lib/features/<feature>/presentation/`
  (`*_state.dart`, `*_controller.dart`, screen) for dashboard, steps, workouts,
  workout_edit, progress, goals, settings, onboarding and running; platform
  contracts and local fallbacks live under `lib/platform/`.
- Shared helpers: `ResumeListener`, `NavReturnNotifier`/`navReturnProvider`,
  `AppTabScope`, `TopDestination`, `StepRing`; `WorkoutsScreen` keeps bottom
  padding clear of the floating navigation.
- `RunningScreen` captures its controller/platform services before `dispose`
  (Riverpod 3 forbids `ref.read` during unmount) and cancels its ticker and
  snapshot subscription on leave.
- Settings mirrors native permission/result flows (activity and notification
  permissions, battery settings, test notification, reminder scheduling,
  clear-all-data confirmation, automatic-tracking toggle) through
  `PlatformServices` and `SettingsRepository`.
- Widget tests added: app boot to onboarding, onboarding finish/skip, running
  start/pause/stop/save, stop cancel, interrupted discard, error retry, and a
  tab-navigation/workout-add/run flow. Full suite = 199 tests passing;
  `flutter analyze` clean.

## Phase 5 implementation notes

- Android native layer ported into `flutter/android/app/src/main/kotlin/...`
  with Hilt/Room removed: `MainActivity` channels, `MotionfitApplication`
  foreground callbacks, `data/NativeStore`, repository adapters,
  `services/` (tracking service, receivers, notification helper, reminder
  scheduler, step sensor), logic/models/utils and notification drawables/strings/colors.
- `NativeStore.ensureSchema` creates the exact v3 schema/defaults/
  `room_master_table` only when the five tables are absent; an existing native
  v3 database is left untouched and opened via `getDatabasePath` on both sides.
- Dart bridge: `native_protocol.dart` (parsers), `native_platform_services.dart`
  (single shared EventChannel subscription, method wrappers, launch/steps/running
  streams), `native_running_tracker.dart` (`NativeRunningTracker`,
  `PedometerStepSource`); `providers.dart`/`main.dart` select native on mobile;
  `app.dart` routes launch/navigation events through go_router.
- iOS `AppDelegate.swift` implements the channel via CoreMotion,
  `UNUserNotificationCenter`, settings links and idle timer;
  `NSMotionUsageDescription` added; battery settings button hidden on iOS.
- Android debug APK builds with `compileSdk 37`. The main manifest declares
  only the local notification/activity-recognition/boot/foreground-service
  permissions and no `INTERNET`; the Flutter template's debug/profile overlays
  still add `INTERNET` for hot reload and VM-service tooling only (release
  manifest is checked in Phase 6/7). `flutter analyze` clean; platform bridge
  unit tests added (7) and full suite = 206 tests passing.
