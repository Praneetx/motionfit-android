# Contributing to Motionfit

Thanks for helping. Motionfit is a small, fully offline fitness tracker for
Android and iOS; the rules below exist to keep it private, predictable and safe
for existing user data.

The current app is the Flutter + drift project in `flutter/`. The legacy native
Android app in `app/` and `benchmark/` is kept until parity sign-off and is not
the place for new feature work unless a change must also keep the legacy build
green.

## Hard constraints

* **No network.** Do not add the `INTERNET` permission, network clients, analytics,
  advertising or crash-reporting SDKs, or any remote push/service dependency.
* **No location or distance features.** GPS, routes, pace and calorie estimation are
  deliberately out of scope. HealthKit / Health Connect were not part of the native
  app and are not added without explicit approval and privacy review.
* **Preserve behaviour and data.** Step checkpoint/delta accounting, manual
  calibration, the truthful tracking status (Active / App-open only / Unavailable /
  Off), monotonic Running timing with pause/resume/recovery, exactly-once workout
  saving and "clear all data" semantics must not change as a side effect.
* **Existing databases must survive.** `fitness_tracker.db` is schema version 3
  (Room and drift both open the same file, tables, indexes and `room_master_table`).
  Any schema change needs a new version-4 drift migration plus generated schema and
  compatibility tests; never edit an already-shipped migration or bump the version
  on existing files.

## Before you start

Read [docs/setup.md](docs/setup.md) for tool versions and SDK setup,
[docs/architecture.md](docs/architecture.md) for the Flutter layer boundaries and
the retained native reference, and
[docs/migration/PARITY.md](docs/migration/PARITY.md) for what is verified and
what remains manual. Useful reference material: [docs/database.md](docs/database.md),
[docs/ui-design.md](docs/ui-design.md), [docs/testing.md](docs/testing.md) and
[docs/limitations.md](docs/limitations.md).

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

## Legacy native Android gates

The native Android app (`app/`, `benchmark/`) is retained until parity sign-off.
If you change legacy code, keep its original gates green (`.\gradlew.bat
:app:assembleDebug`, `:app:testDebugUnitTest`, `:app:lintDebug`,
`:app:assembleDebugAndroidTest`; Windows example):

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
.\gradlew.bat :app:assembleDebug
.\gradlew.bat :app:testDebugUnitTest
.\gradlew.bat :app:lintDebug
.\gradlew.bat :app:assembleDebugAndroidTest
```

If you touch the benchmark module, also run `.\gradlew.bat :benchmark:assembleBenchmark`.
Do not add a lint baseline to silence warnings; fix the warning or explain why it is
acceptable in the pull request.

Instrumented tests (`:app:connectedDebugAndroidTest`) and Macrobenchmark need a device
or emulator. If you cannot run them, say so explicitly — "compiled" is not "passed".

### Legacy native code layout

* Compose screens: `app/src/main/kotlin/.../ui/screens/<area>/`
* Shared Compose components and the design tokens: `ui/components/`, `ui/theme/`
* Hilt ViewModels (StateFlow + SharedFlow events): `viewmodels/`
* Routes: `ui/navigation/Routes.kt` (type-safe `@Serializable` destinations)
* Room entities/DAOs/migrations: `database/`; repositories wrap them
* Pure logic in Kotlin `object`s under `logic/` — cover changes with JVM tests
* Services, receivers and the legacy Goals screen remain Java under `java/`

## Tests

* Flutter: add or extend feature tests under `flutter/test/` (logic, repository
  with in-memory drift, controller/widget, schema compatibility); update golden
  tests only on the generation host; add integration coverage for channel flows.
* Legacy native: add JVM tests for logic changes (`app/src/test/java`) and Compose
  instrumentation tests under `app/src/androidTest/java`.

## Commits and pull requests

* Keep commits focused and the subject imperative, under ~70 characters.
* Never commit local agent folders or build output (`.taste-skill/`, `graphify-out/`,
  `build/`); they are ignored. The only committed database fixture is
  `flutter/test/fixtures/room_v3_fitness_tracker.db`.
* Do not force-push shared branches. Remote pushes and releases are the maintainer's
  call; migration commits stay local on `flutter-migration` until approved.
* In the pull request, list what was actually run, what was only compiled and what was
  not run, plus any migration or behaviour notes.

## Privacy

Keep [PRIVACY.md](PRIVACY.md) accurate. Any change that stores a new kind of data,
requests a permission or touches notifications must update it in the same pull request.
Offline-only audits (`flutter/tool/audit_dependencies.sh`,
`flutter/tool/check_release_manifest.sh`) and `ios/Runner/PrivacyInfo.xcprivacy`
must stay truthful.
