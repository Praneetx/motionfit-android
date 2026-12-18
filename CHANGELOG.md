# Changelog

All notable changes to Motionfit are recorded here. The project uses
`MAJOR.MINOR.PATCH` version names; Android version codes increase monotonically.

## 2.1.0 — Flutter + drift release (2026-12-18)

First release of the cross-platform Flutter + drift app (`2.1.0+4`, versionCode 4)
for Android and iOS. The legacy native Android app is removed in this release and
the repository is Flutter-only.

### Added

* Cross-platform Flutter 3.50 app in `flutter/` for Android and iOS with full
  feature parity to native 2.0.0: Today, Run, Workouts, Workout edit, Progress,
  Steps detail, Goals, Settings and Onboarding.
* Riverpod 3 + codegen controllers and Freezed 4 immutable state per feature;
  typed `go_router` navigation with four-branch `StatefulShellRoute`.
* drift 2.36 database layer with the exact Room v3 schema (`fitness_tracker.db`,
  five tables/indexes, `room_master_table`, `user_version = 3`) and Room v3
  fixture test proving data survives opening a native database.
* Wise design system as Flutter `ThemeExtension` tokens and reusable widgets,
  gallery and golden tests; glass tokens (`WiseGlassTokens`, `GlassSurface`),
  `AdaptiveLayout`, `StatusPill` and a refreshed dark palette across screens.
* Design and product docs `DESIGN.md`, `PRODUCT.md` and the `.impeccable/` audit
  artifacts.
* Android Kotlin bridge in `flutter/android`: `MainActivity` Method/EventChannels,
  `ActivityTrackingService` foreground service, receivers, `NativeStore`,
  notifications and legacy intent extras preserved.
* iOS Swift bridge in `flutter/ios`: `CMPedometer`, `UNUserNotificationCenter`,
  settings links, idle timer, `NSMotionUsageDescription` and
  `PrivacyInfo.xcprivacy`.
* Android integration smoke test, 365-day performance harness and
  `test_driver/integration_test.dart` report writer; controller, tracker and
  `GlassSurface` unit/widget tests.
* CI: `.github/workflows/flutter-ci.yml` (analyze, tests, audits, Android
  debug/release, iOS no-codesign), `.github/workflows/flutter-release.yml`
  (tag/manual release artifacts + symbols, and a GitHub Release published from
  `v*` tags with APK, AAB, symbols and unsigned iOS archive attached), and
  privacy/manifest audit scripts `flutter/tool/audit_dependencies.sh` and
  `flutter/tool/check_release_manifest.sh`.
* Migration docs: `docs/migration/INVENTORY.md`, `DECISIONS.md`, `PARITY.md`
  (historical record).

### Changed

* Android version code raised to 4 (`2.1.0+4`) so the Flutter app can upgrade
  in place over native `2.0.0` (versionCode 2) with the same application ID and
  signing key.
* Release Android build enables explicit R8 minify/resource shrinking with
  `proguard-rules.pro`; release dependency manifest verified free of network and
  location permissions.
* All GitHub Actions workflows pin third-party actions to commit SHAs.
* Docs updated for the Flutter-only 2.1.0 release: `README.md`,
  `docs/architecture.md`, `docs/setup.md`, `docs/testing.md`,
  `docs/limitations.md`, `docs/database.md`, `docs/ui-design.md`,
  `CONTRIBUTING.md`, `PRIVACY.md`, `PRODUCT.md`.

### Removed

* Legacy native Android app (`app/`, `benchmark/`), root Gradle build files and
  `.github/workflows/android-ci.yml`.

### Fixed

* Launch/navigation events arriving while the Flutter scheduler is idle are now
  routed immediately instead of waiting for an unrelated frame.
* Android `NativeStore` applies `PRAGMA busy_timeout` via `rawQuery` rather than
  `execSQL` (which Android rejects for row-returning statements).

### Known limits / not yet done

* Profile/release performance numbers vs native baseline, physical-device
  testing, real installed-APK upgrade, iOS build/run on macOS CI and release
  signing remain manual tasks (see `docs/migration/PARITY.md`).
* HealthKit / Health Connect are not added; iOS automatic tracking is app-active
  only (no always-on background step service).

## 2.0.0 — native Android (baseline)

* Prior native Android release: Today, Run, Workouts, Progress, Steps, Settings,
  Goals and Onboarding; Room schema 3; optional foreground step tracking,
  reminders and running timer with steps/cadence; no network/location/health
  integrations. See `docs/v2-spec.md` and `docs/v2-plan.md`.
