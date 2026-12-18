# Contributing to Motionfit

Thanks for helping. Motionfit is a small, fully offline fitness tracker for
Android and iOS; the rules below exist to keep it private, predictable and safe
for existing user data.

The app is the Flutter + drift project in `flutter/`. (The legacy native Android
app was removed in 2.1.0; notes in `docs/migration/` are a historical record.)

## Hard constraints

* **No network.** Do not add the `INTERNET` permission, network clients, analytics,
  advertising or crash-reporting SDKs, or any remote push/service dependency.
* **No location or distance features.** GPS, routes, pace and calorie estimation are
  deliberately out of scope. HealthKit / Health Connect are not included without
  explicit approval and privacy review.
* **Preserve behaviour and data.** Step checkpoint/delta accounting, manual
  calibration, the truthful tracking status (Active / App-open only / Unavailable /
  Off), monotonic Running timing with pause/resume/recovery, exactly-once workout
  saving and "clear all data" semantics must not change as a side effect.
* **Existing databases must survive.** `fitness_tracker.db` is schema version 3
  (same file, tables, indexes and `room_master_table` as earlier native releases).
  Any schema change needs a new version-4 drift migration plus generated schema and
  compatibility tests; never edit an already-shipped migration or bump the version
  on existing files.

## Before you start

Read [docs/setup.md](docs/setup.md) for tool versions and SDK setup,
[docs/architecture.md](docs/architecture.md) for the Flutter layer boundaries, and
[docs/migration/PARITY.md](docs/migration/PARITY.md) for the historical parity
record and remaining manual checks. Useful reference material:
[docs/database.md](docs/database.md), [docs/ui-design.md](docs/ui-design.md),
[docs/testing.md](docs/testing.md) and [docs/limitations.md](docs/limitations.md).

## Build and test gates (Flutter app)

Every Flutter change must keep these green (see the root [README.md](README.md)
for the full command list):

```bash
cd flutter
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test                    # CI runs: flutter test --exclude-tags golden
bash tool/audit_dependencies.sh
bash tool/check_release_manifest.sh   # after a release build/manifest exists
```

If you touch platform channels, also run the integration smoke on an emulator or
device (`flutter test integration_test/app_test.dart -d <device>`). If you
touch the performance harness, run `flutter drive --debug --no-dds ...` (and
profile/release on a trusted host; see `docs/migration/PARITY.md`).

Do not weaken tests or exclude checks to silence failures. If a device/emulator
or macOS check cannot be run, say so explicitly — "compiled" is not "passed".

## Code layout (Flutter app)

* Features: `flutter/lib/features/<feature>/{domain,data,presentation}/` with
  Riverpod codegen controllers, Freezed state and screens.
* Shared dependency graph/providers: `flutter/lib/core/providers.dart`.
* Database/tables/constants: `flutter/lib/core/db/`; DAOs per feature under
  `lib/features/*/data/`.
* Design tokens and shared widgets: `lib/core/theme/`, `lib/shared/widgets/`.
* Platform contracts and bridges: `lib/platform/`; Android Kotlin in
  `flutter/android/app/src/main/kotlin/io/github/praneetx/motionfit/`; iOS Swift
  in `flutter/ios/Runner/AppDelegate.swift`.
* Generated files (`.g.dart`, `.freezed.dart`, drift schema/test helpers) are
  committed. Regenerate with `dart run build_runner build --delete-conflicting-outputs`
  (Windows Application Control hosts: add `--force-jit`).

Match the existing style: Wise design tokens instead of ad-hoc colors and sizes,
48dp touch targets, semantics labels for icon-only controls, and widget keys for
new interactive UI.

## Tests

* Flutter: add or extend feature tests under `flutter/test/` (logic, repository
  with in-memory drift, controller/widget, schema compatibility); update golden
  tests only on the generation host; add integration coverage for channel flows.

## Releases

1. Bump `version` in `flutter/pubspec.yaml` (`X.Y.Z+N`, increasing the Android
   version code `N`) and move the `CHANGELOG.md` entries under the new version.
2. Commit on `main`, create an annotated tag `vX.Y.Z` and push both.
3. The tag triggers `.github/workflows/flutter-release.yml`, which builds the
   release APK, AAB, split-debug symbols and unsigned iOS archive and publishes
   them as a GitHub Release.

## Commits and pull requests

* Keep commits focused and the subject imperative, under ~70 characters.
* Never commit local agent folders or build output (`.taste-skill/`, `graphify-out/`,
  `build/`); they are ignored. The only committed database fixture is
  `flutter/test/fixtures/room_v3_fitness_tracker.db`.
* Do not force-push shared branches. Remote pushes and releases are the maintainer's
  call.
* In the pull request, list what was actually run, what was only compiled and what was
  not run, plus any migration or behaviour notes.

## Privacy

Keep [PRIVACY.md](PRIVACY.md) accurate. Any change that stores a new kind of data,
requests a permission or touches notifications must update it in the same pull request.
Offline-only audits (`flutter/tool/audit_dependencies.sh`,
`flutter/tool/check_release_manifest.sh`) and `ios/Runner/PrivacyInfo.xcprivacy`
must stay truthful.
