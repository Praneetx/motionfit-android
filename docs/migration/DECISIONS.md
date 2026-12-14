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
