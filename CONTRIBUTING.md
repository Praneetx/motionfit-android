# Contributing to Motionfit

Thanks for helping. Motionfit is a small, fully offline Android fitness tracker; the
rules below exist to keep it private, predictable and safe for existing user data.

## Hard constraints

* **No network.** Do not add the `INTERNET` permission, network clients, analytics,
  advertising or crash-reporting SDKs, or any remote push/service dependency.
* **No location or distance features.** GPS, routes, pace and calorie estimation are
  deliberately out of scope.
* **Preserve behaviour and data.** Step checkpoint/delta accounting, manual
  calibration, the truthful tracking status (Active / App-open only / Unavailable /
  Off), monotonic Running timing with pause/resume/recovery, exactly-once workout
  saving and "clear all data" semantics must not change as a side effect.
* **Existing databases must survive.** `fitness_tracker.db` is opened by Room at
  schema version 3. Any schema change needs a new migration and a test; never edit an
  already-shipped migration.

## Before you start

Read [docs/setup.md](docs/setup.md) for tool versions and SDK setup, and
[docs/architecture.md](docs/architecture.md) for the layer boundaries. Useful
reference material: [docs/database.md](docs/database.md),
[docs/ui-design.md](docs/ui-design.md), [docs/testing.md](docs/testing.md) and
[docs/limitations.md](docs/limitations.md).

## Build and test gates

Every change must keep these green (Windows example; use `./gradlew` elsewhere):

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

## Code layout

* Compose screens: `app/src/main/kotlin/.../ui/screens/<area>/`
* Shared Compose components and the design tokens: `ui/components/`, `ui/theme/`
* Hilt ViewModels (StateFlow + SharedFlow events): `viewmodels/`
* Routes: `ui/navigation/Routes.kt` (type-safe `@Serializable` destinations)
* Room entities/DAOs/migrations: `database/`; repositories wrap them
* Pure logic in Kotlin `object`s under `logic/` — cover changes with JVM tests
* Services, receivers and the legacy Goals screen remain Java under `java/`

Match the existing style: Wise design tokens instead of ad-hoc colors and sizes, 48dp
touch targets, content descriptions for icon-only controls, and test tags for new
interactive UI.

## Tests

* Add or extend JVM tests for logic changes (`app/src/test/java`).
* Flow/state changes should get a Turbine test; ViewModel tests may use Robolectric
  with in-memory Room (see `OnboardingViewModelTest` and `SettingsViewModelTest`).
* UI changes should extend the Compose instrumentation tests under
  `app/src/androidTest/java`.

## Commits and pull requests

* Keep commits focused and the subject imperative, under ~70 characters.
* Never commit local agent folders or build output (`.taste-skill/`, `graphify-out/`,
  `build/`); they are ignored.
* Do not force-push shared branches. Remote pushes and releases are the maintainer's
  call.
* In the pull request, list what was actually run, what was only compiled and what was
  not run, plus any migration or behaviour notes.

## Privacy

Keep [PRIVACY.md](PRIVACY.md) accurate. Any change that stores a new kind of data,
requests a permission or touches notifications must update it in the same pull request.
