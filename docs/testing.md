# Testing

This file records **what was actually executed** and what happened. Status values are
`PASS`, `FAIL` or `NOT RUN`.

## Flutter migration status — 2026-12-15 (current)

Environment: Windows, Flutter 3.50.3 / Dart 3.14.3, Android emulator
`Medium_Phone_API_37.0` (API 37, `emulator-5554`). Full details and the parity
matrix are in [`docs/migration/PARITY.md`](migration/PARITY.md).

| Check | Command | Result | Status |
|---|---|---|---|
| Analyzer | `flutter analyze` | No issues found | **PASS** |
| Unit + widget + golden tests | `flutter test` | 210 tests, 0 failed | **PASS** |
| Offline/privacy/dependency audit | `bash tool/audit_dependencies.sh` | Offline-only production deps, Android permissions and iOS privacy declarations OK | **PASS** |
| Release manifest audit | `bash tool/check_release_manifest.sh` | No network/location permissions in merged release manifests | **PASS** |
| Debug APK | `flutter build apk --debug` | APK produced | **PASS** |
| Integration smoke (emulator API 37) | `flutter test integration_test/app_test.dart -d emulator-5554` | `+2: All tests passed!` (full UI flow + native bridge queries) | **PASS** |
| Performance harness (debug smoke) | `flutter drive --debug --no-dds -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/performance_test.dart` | Passed; `build/performance_report.json` written for 5 phases | **PASS (smoke only)** |
| Release/profile AOT build | `flutter build apk --release --obfuscate --split-debug-info=build/symbols`; `flutter drive --profile ...` | Blocked before packaging by host Application Control policy on `gen_snapshot.exe`/`font-subset.exe` | **NOT RUN (host blocked)** |
| macOS iOS build | `flutter build ios --release --no-codesign` | requires macOS/Xcode | **NOT RUN** |
| GitHub Actions workflows | `.github/workflows/flutter-ci.yml`, `flutter-release.yml` | added; not yet observed at the time of this run (see the 2.1.0 release run) | **NOT RUN** |
| Representative profile/release performance vs native baseline | reference device + native baseline | not measured; debug timings are not comparable | **NOT RUN** |
| Physical-device sensor/notification/FGS/reboot/OEM checks and installed-APK upgrade | manual device matrix | not performed | **NOT RUN** |
| iOS runtime checks (CMPedometer, notifications, app-open-only behaviour) | simulator/device | not performed | **NOT RUN** |

Notes:

* Golden tests (`test/shared/design_system_golden_test.dart`) are tagged `golden`
  and run locally on Windows; CI excludes the tag because rasterisation is
  platform-specific (`dart_test.yaml`).
* The integration smoke test passed on API 37 emulator: onboarding skip, tab
  navigation, workout creation, run open/close, plus native `getDatabasePath`,
  `getTrackingStatus` and `notificationsEnabled` queries.
* The performance harness seeds 365 days × 2 workouts/day in memory and records
  `startup_365_day_profile`, `today_to_workouts`, `workouts_to_progress`,
  `progress_to_today`, `today_to_run`. Debug JIT + software-rendered emulator
  numbers are functional smoke only; profile/release numbers and the native
  baseline must be captured on the same reference device before performance
  sign-off.
* No emulator sensor, physical device, real notification/FGS, reboot or in-place
  native→Flutter upgrade test has been executed.

The sections below record the legacy native Android test status (historical; the
native app was removed in 2.1.0).

## Current status — compose-migration branch (2026-12-05)

Windows build machine, JDK from Android Studio JBR, Gradle 9.6.0, AGP 9.4.0,
SDK platform 37. No emulator or device was connected, so nothing below ran on
hardware.

| Check | Command | Result | Status |
|---|---|---|---|
| Debug build | `./gradlew.bat :app:assembleDebug` | APK produced | **PASS** |
| JVM tests | `./gradlew.bat :app:testDebugUnitTest` | 102 tests, 0 failures (13 classes) | **PASS** |
| Lint | `./gradlew.bat :app:lintDebug` | 0 errors, 161 warnings, no baseline | **PASS** |
| Instrumented test build | `./gradlew.bat :app:assembleDebugAndroidTest` | test APK compiles | **PASS** |
| Benchmark test build | `./gradlew.bat :benchmark:assembleBenchmark` | test APK compiles | **PASS** |
| Benchmark target build | `./gradlew.bat :app:assembleBenchmark` | R8-shrunk APK produced | **PASS** |
| Connected instrumented tests | `./gradlew.bat :app:connectedDebugAndroidTest` | needs a device | **NOT RUN** |
| Macrobenchmark startup | `./gradlew.bat :benchmark:connectedBenchmarkAndroidTest` | needs a device | **NOT RUN** |
| Baseline Profile generation | device run + `profileinstaller` | not started | **NOT RUN** |
| CI workflow | `.github/workflows/android-ci.yml` | added; not yet observed on GitHub | **NOT RUN** |

The two new ViewModel test classes (`OnboardingViewModelTest`, 3 tests and
`SettingsViewModelTest`, 4 tests) run the real repositories against in-memory Room
under Robolectric and assert `StateFlow`/`SharedFlow` emissions with Turbine.

## V2 baseline (2026-10-27, historical)

Environment used for the final V2 verification (2026-10-27):

* Windows 10, JDK 25 (Android Studio JBR), Gradle 9.6.0, AGP 9.4.0, Android SDK
  platform 37.
* Emulator `emulator-5554`: API 30, 1080×1920 at 480 dpi (360×640 dp), no
  step-counter sensor. Automated tests ran at font scale `1.0`; the manual layout
  checks below ran at `1.3` unless stated otherwise.
* Instrumented tests clear only this emulator's app data.

## Build, packaging and policy checks

| Test | Command / check | Expected | Actual | Status |
|---|---|---|---|---|
| Debug build | `.\gradlew.bat assembleDebug --rerun-tasks` | APK produced | `BUILD SUCCESSFUL in 52s`; APK produced | **PASS** |
| JVM tests | `.\gradlew.bat testDebugUnitTest --rerun-tasks` | all pass | `BUILD SUCCESSFUL in 19s`; 95 tests, 0 failures, 0 errors | **PASS** |
| Instrumented test build | `.\gradlew.bat assembleDebugAndroidTest` | test APK compiles | `BUILD SUCCESSFUL in 8s` | **PASS** |
| Connected tests | `.\gradlew.bat connectedDebugAndroidTest` | all pass | `BUILD SUCCESSFUL in 5m 50s`; 104 tests, 0 failures, 0 errors | **PASS** |
| Lint | `.\gradlew.bat lintDebug` | no source errors, no baseline | `BUILD SUCCESSFUL in 41s`; **0 errors, 105 warnings** | **PASS** |
| Version metadata | inspect debug APK | `versionCode 2`, `versionName 2.0.0` | `versionCode='2' versionName='2.0.0'` | **PASS** |
| Settings version display | emulator UI | `Version 2.0.0` | `Version 2.0.0` after scrolling Settings | **PASS** |
| No internet permission | inspect APK manifest | no `INTERNET` | `POST_NOTIFICATIONS`, `ACTIVITY_RECOGNITION`, `RECEIVE_BOOT_COMPLETED`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_HEALTH`; no `INTERNET` | **PASS** |
| No location / wake-lock permission | inspect APK manifest | no location or `WAKE_LOCK` | none present | **PASS** |
| No new third-party dependency | diff from V1 baseline | no dependency addition | `app/build.gradle` adds only `buildConfig true` (generated `BuildConfig`) and the V2 version fields; dependency list unchanged | **PASS** |
| Fonts bundled | inspect APK resources | Inter TTFs packaged | bundled in `res/font` | **PASS** |

The 105 lint warnings are non-error warnings (unused resources, overdraw/layout
performance and related checks). No lint baseline was added, and there are no source
errors. The environment-only `local.properties` path is ignored and not committed.

## JVM unit tests

Command: `.\gradlew.bat testDebugUnitTest --rerun-tasks`

Result: **95 tests, 0 failures, 0 errors** (11 test classes).

| Test class | Tests | Status |
|---|---|---|
| `logic.ActivitySummaryCalculatorTest` | 7 | **PASS** |
| `logic.CadenceTrackerTest` | 9 | **PASS** |
| `logic.GoalProgressCalculatorTest` | 10 | **PASS** |
| `logic.RunningSessionClockTest` | 9 | **PASS** |
| `logic.RunningSessionControllerTest` | 9 | **PASS** |
| `logic.StepCountEngineTest` | 21 | **PASS** |
| `logic.TrackingModeResolverTest` | 8 | **PASS** |
| `logic.WorkoutDurationTest` | 3 | **PASS** |
| `utils.DateUtilsTest` | 8 | **PASS** |
| `utils.LoadResultTest` | 2 | **PASS** |
| `utils.ValidationUtilsTest` | 9 | **PASS** |

Coverage includes step checkpoint/delta/calibration/day-rollover rules, sensor resets,
cadence validity and reset, Running clock pause/resume/recovery, duration rounding,
tracking-mode fallback rules, date boundaries, validation, goal percentages and
aggregation.

## Instrumented tests

Command: `.\gradlew.bat connectedDebugAndroidTest`

Result: **104 tests, 0 failures, 0 errors** (20 test classes) on API 30 emulator
`emulator-5554`.

| Test class | Tests | Status |
|---|---|---|
| `DatabaseInstrumentedTest` | 7 | **PASS** |
| `database.DatabaseMigrationTest` | 4 | **PASS** |
| `NavigationTest` | 5 | **PASS** |
| `OnboardingTest` | 2 | **PASS** |
| `ProgressStepHistoryTest` | 2 | **PASS** |
| `RunningScreenTest` | 4 | **PASS** |
| `StepHistoryAdapterTest` | 1 | **PASS** |
| `TodayStepsTest` | 4 | **PASS** |
| `UiAccessibilityTest` | 13 | **PASS** |
| `WorkoutRunningMetadataTest` | 5 | **PASS** |
| `WorkoutsProgressTest` | 8 | **PASS** |
| `repositories.DashboardRepositoryTest` | 4 | **PASS** |
| `repositories.RunningSessionRepositoryTest` | 14 | **PASS** |
| `repositories.SettingsRepositoryTest` | 3 | **PASS** |
| `repositories.StepsRepositoryTest` | 13 | **PASS** |
| `repositories.SummaryRepositoryResultTest` | 2 | **PASS** |
| `repositories.WorkoutRepositoryResultTest` | 2 | **PASS** |
| `repositories.WorkoutRepositoryTest` | 5 | **PASS** |
| `services.RunningServiceBindingTest` | 5 | **PASS** |
| `services.TrackingServiceBindingTest` | 1 | **PASS** |

Key instrumented coverage:

* **Genuine V1 → V2 migration:** `DatabaseMigrationTest` creates a version-1 database,
  upgrades through the real helper, verifies version 2/schema/new NULL columns, checks
  the old rows survive, and reopens the upgraded database.
* **Step checkpoint contract:** first reading, delta, duplicate, decreasing/reset
  reading, manual calibration, stale-checkpoint retry, midnight carry and one row per
  date.
* **Running transaction:** one active singleton, second-start rejection, pause/resume,
  interrupted snapshots, exact finish insert/delete, finish-twice protection,
  rollback/retry, late sensor baseline, reboot-safe recovery and discard.
* **UI/service:** five-tab navigation, Run screen states, Steps detail entry, onboarding,
  Progress history/empty state, exact Running metadata, 360dp/1.3× layout assertions and
  service binding.
* **Data reset:** removes records and any in-progress run, resets goals and the new V2
  settings.

Run note: one earlier full-suite rerun aborted at `ProgressStepHistoryTest` with an
empty failure and an emulator focus/transition timeout. The class passed when rerun
alone, and the final full suite above completed with 104/104 passing. No test was
weakened to hide a product failure.

## Manual emulator matrix

These rows were actually run on the API 30 emulator. They are not a claim about a
physical device.

| Check | Expected | Actual | Status |
|---|---|---|---|
| Onboarding at 360dp / 1.3× | privacy/auto copy and both actions visible | title, privacy copy, “Save goals and continue” and “Skip for now” visible; skip reached Today | **PASS** |
| Today + five-tab nav at 360dp / 1.3× | Today, Run, Workouts, Progress, Settings visible and unclipped | all five labels visible; content scrolls under the floating nav | **PASS** |
| Settings at 360dp / 1.3× | auto/reminder cards stack and scroll | cards stack; controls remain usable; screen scrolls | **PASS** |
| Settings version at 1.0× | `Version 2.0.0` | shown after scrolling | **PASS** |
| Steps detail at 360dp / 1.3× | back action visible, no floating nav | back and title visible; no floating nav; screen scrolls | **PASS** |
| Progress seven-day history layout | history card and empty state usable | manual layout check at 360dp / 1.3×; history/empty data states also covered by automated tests | **PASS** |
| Running ready/live at 360dp / 1.3× | Start, Pause/Stop reachable above metrics | Start visible; Pause and Stop visible above Steps/Cadence; timer ticked | **PASS** |
| Running stop confirmation | no save without confirmation | “Stop and save this run?” dialog with Save/Keep running | **PASS** |
| Running summary auto-scroll | saved card brought into view | summary card auto-scrolled to top; `Duration 00:50 \| steps unavailable` shown on the sensorless emulator | **PASS** |
| Running timer-only fallback | timer works; steps/cadence show `—` | timer ran; Steps/Cadence showed `—`; summary saved with steps unavailable | **PASS** |
| TalkBack end-to-end | all screens usable with TalkBack | not performed | **NOT RUN** |
| Reduced-motion behaviour | animations skipped at system scale 0 | not performed manually | **NOT RUN** |
| RTL layout | mirrored/padded correctly | not performed | **NOT RUN** |
| API 33+ notification permission | grant/deny and channel-blocked states | emulator is API 30; not performed | **NOT RUN** |
| Real tracking/Running notification actions | Pause/Resume/Stop actions on a real notification | not performed | **NOT RUN** |
| FGS background/screen-off/process death | timer/steps persist and recover | not performed manually; in-process repository/service tests pass | **NOT RUN** |
| Reboot and boot restore | reminder restored; run recovery behaves | not performed | **NOT RUN** |
| OEM battery optimisation / force-stop | documented fallback, no false ACTIVE claim | not performed on a physical/OEM device | **NOT RUN** |
| Physical sensor accuracy | real step counts, no double counting | no physical sensor available | **NOT RUN** |
| Real V1→V2 APK upgrade | installed V1 data survives upgrade | genuine V1 database migration test passes; actual installed-APK upgrade not performed | **NOT RUN** |
| Tablet / landscape | usable layout | not performed | **NOT RUN** |
| Keyboard/IME | forms remain usable | not performed manually | **NOT RUN** |

## Reproducing these results

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
.\gradlew.bat assembleDebug --rerun-tasks
.\gradlew.bat testDebugUnitTest --rerun-tasks
.\gradlew.bat assembleDebugAndroidTest
.\gradlew.bat connectedDebugAndroidTest
.\gradlew.bat lintDebug
```

Reports:

* JVM HTML: `app\build\reports\tests\testDebugUnitTest\index.html`
* Connected XML: `app\build\outputs\androidTest-results\connected\debug\`
* Lint HTML: `app\build\reports\lint-results-debug.html`

Physical-device, real notification, reboot, OEM, TalkBack and installed-APK upgrade
rows remain `NOT RUN` until they are actually executed.
