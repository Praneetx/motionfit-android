# Architecture

Motionfit is an **offline-first** fitness tracker for Android and iOS. There is
no backend, no cloud database, no login and no `INTERNET` permission. The UI,
business logic, platform services and data all live on the device.

The current implementation is the Flutter + drift app in [`flutter/`](../flutter/).
The legacy native Android app in [`app/`](../app/) is retained on this branch
until parity sign-off (see [`docs/migration/PARITY.md`](migration/PARITY.md));
its architecture is described under "Legacy native architecture" below.

## Flutter architecture (current)

```
+------------------------------------------------------------------+
| Presentation: MaterialApp.router + go_router typed routes         |
| StatefulShellRoute (Today, Workouts, Progress, Settings) + top-  |
| level Run, Steps, Goals, Onboarding, Workout edit                |
| Riverpod 3 codegen controllers + Freezed immutable state + events |
| Wise design system: ThemeExtension tokens + shared widgets        |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
| Domain / repositories (one per feature)                          |
| Dashboard, Workouts, WorkoutEdit, Progress/Summary, Steps,        |
| Settings, Onboarding, Goals, Running; pure logic in domain/       |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
| Data: drift 2.36 DAOs over SQLite fitness_tracker.db (v3)         |
| Same 5 tables/indexes as Room; room_master_table + user_version 3 |
| created/preserved; conditional step writes + finish transaction   |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
| Platform bridge (Android Kotlin / iOS Swift)                      |
| /platform MethodChannel + /events EventChannel                    |
| Android: ActivityTrackingService FGS, receivers, NativeStore,     |
| notification helper, legacy intent extras                         |
| iOS: CMPedometer, UNUserNotificationCenter, settings, idle timer  |
+------------------------------------------------------------------+
```

### Flutter request and state flow

* **UI → controller → repository → drift DAO.** Screens watch one Riverpod
  controller per feature; controllers hold immutable Freezed state, use request
  IDs / mounted guards for async safety and expose one-shot events for toasts,
  dialogs and navigation. `lib/core/providers.dart` wires the dependency graph.
* **Shared database.** `MotionfitDatabase` (`lib/core/db/database.dart`) uses
  drift `schemaVersion = 3` with explicit table/column/index names from
  `db_constants.dart`. Fresh installs seed default goal/settings and write the
  Room `room_master_table` identity; existing native files are opened untouched.
* **Native tracking on Android.** `MainActivity` binds `ActivityTrackingService`
  and implements the `/platform` MethodChannel and `/events` EventChannel.
  The service keeps the foreground `TYPE_STEP_COUNTER` pipeline, receivers,
  notifications (channels `activity_reminders` / `automatic_step_tracking`, IDs
  1001/1002), legacy intent extras and `tracking_status` prefs. The native
  service uses `NativeStore` over the same `fitness_tracker.db`; step changes
  are pushed to Dart through `/events` so visible screens refresh.
* **iOS bridge.** `AppDelegate.swift` provides CoreMotion (`CMPedometer`)
  permission/step queries, `UNUserNotificationCenter` permissions/reminders/test
  notifications, app settings link, idle timer and the Application Support DB
  path. iOS automatic tracking is app-active only; no location, health,
  background-mode or tracking declarations exist.
* **Hermetic tests.** `nativePlatformEnabledProvider` is false unless
  `main()` selects native services on Android/iOS, so unit/widget/golden tests
  use `LocalPlatformServices` / `LocalRunningTracker` and in-memory drift.
  `NativePlatformServices` and the event protocol are tested with mock method
  handlers.

### Performance and test harness

`flutter/integration_test/app_test.dart` covers the full UI flow plus native
bridge smoke queries. `flutter/integration_test/performance_test.dart` seeds
365 days of steps and workouts and measures startup and key transitions using
`IntegrationTestWidgetsFlutterBinding.watchPerformance`;
`flutter/test_driver/integration_test.dart` writes `performance_report.json`.
Profile/release timing vs the native baseline remains a manual/CI reference-device
task (`docs/migration/PARITY.md`).

## Legacy native architecture (reference)

`app/` is the original native Android implementation (Kotlin/Compose UI, Room,
Hilt, Java services/receivers). It is kept for comparison until a separate
maintainer-approved removal. The remainder of this document describes it.

### Layers

```
+------------------------------------------------------------------+
|  UI layer                                                        |
|  MainActivity: Jetpack Compose + Navigation Compose destinations |
|  Hilt ViewModels expose StateFlow state and SharedFlow events    |
|  Legacy: GoalsActivity (Java + XML), launched from Settings      |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
|  Application logic                                               |
|  Kotlin: StepCountEngine, RunningSessionClock/Controller,        |
|          CadenceTracker, WorkoutDuration, GoalProgressCalculator, |
|          ActivitySummaryCalculator                               |
|  Java: ValidationUtils, DateUtils, FormatUtils                   |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
|  Tracking / notification layer                                   |
|  ActivityTrackingService + StepCounterSource + NotificationHelper |
|  ReminderScheduler + ReminderReceiver + BootReceiver             |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
|  Data access                                                     |
|  Repositories over Room DAOs, parameterised SQL, transactions    |
|  MotionfitDatabase (schema 3, migrated from the version-2 file)  |
+------------------------------+-----------------------------------+
                               v
+------------------------------------------------------------------+
|  SQLite: daily_steps, workouts, fitness_goals, app_settings,     |
|          running_sessions                                        |
+------------------------------------------------------------------+
```

Activities never contain SQL, and repositories never touch views. The service owns the
step sensor, the Running clock and the Running session lifecycle; the Running screen is
a thin observer that renders immutable snapshots and sends commands.

## Request flow: automatic daily steps

1. `ActivityTrackingService` starts only when automatic counting is enabled, activity
   access is granted, the sensor exists and Android permits the foreground service (or
   the app is visible for the app-open-only fallback).
2. `StepCounterSource` registers `TYPE_STEP_COUNTER`. No step-detector or
   accelerometer-peak source is used.
3. A raw reading is passed to the pure `StepCountEngine`, which compares it with the
   persisted `daily_steps.last_raw_sensor` checkpoint and returns a delta, an absolute
   calibration, or no write.
4. `StepsRepository` applies the write inside a transaction. Sensor writes are
   conditional on the checkpoint that was read; a concurrent manual calibration wins,
   and the service reloads and reapplies the reading instead of overwriting it.
5. The service broadcasts a daily-steps-changed signal; visible screens re-read the
   database.

A manual total goes through the Steps destination → `ActivityTrackingService.calibrate`
(which falls back to `StepsRepository` when no live service exists). When a raw
reading is available it becomes the new checkpoint, so the correction is not undone by
the next sensor reading. The sensor remains the automatic source of truth; manual entry
is an explicit calibration.

## Request flow: Running

1. The Run destination observes `RunningViewModel`, which binds to
   `ActivityTrackingService` and receives `RunningSnapshot` callbacks on the main
   thread.
2. The service owns the monotonic clock (`SystemClock.elapsedRealtime()`), the
   `CadenceTracker`, and a singleton `running_sessions` row through
   `RunningSessionRepository`.
3. Start creates the singleton row. Pause/resume update the clock snapshot. A periodic
   snapshot persists duration and steps so ordinary backgrounding or process death does
   not lose the run.
4. If the process/device restarts, the persisted boot count and elapsed values mark the
   run interrupted. Recovery freezes the last persisted duration and offers Resume,
   Finish and save, or Discard. Downtime is never added.
5. Finish runs in one transaction: re-read the session, compute exact duration, insert
   one `Running` workout, delete the session, commit. Any failure rolls back and leaves
   the session for retry. A second finish cannot insert a second workout.
6. The Running notification (when the service is foreground) has exactly Pause/Resume
   and Stop actions. Stop opens the Run destination with a confirmation flag; it never
   silently saves.

## Lifecycle and tracking fallbacks

`MotionfitApplication` tracks whether at least one Motionfit Activity is started. That
signal lets the service run its app-visible fallback only while a screen is present.

The effective daily-tracking state is resolved by `TrackingModeResolver`:

| State | Meaning |
|---|---|
| `OFF` | automatic counting is disabled |
| `ACTIVE` | foreground service actually started and its notification is visible |
| `APP_OPEN_ONLY` | notifications are blocked or Android rejected the service; counting only while a screen is open |
| `UNAVAILABLE` | no step counter or activity permission denied |

`ACTIVE` is never claimed merely because the user flipped a switch. A rejected
foreground-service start falls back to app-visible counting and reports that truthfully.

Running is deliberately not promoted to a hidden background timer. If activity access
is denied, the timer-only fallback stays app-visible. If notifications are blocked, live
updates may stop when the screen is left; the timer is saved when the user returns.

## Data and persistence

* A single `MotionfitDatabase` (Room, process-wide singleton) owns the SQLite file
  `fitness_tracker.db`. The hand-written version-2 schema is upgraded in place by the
  2 → 3 migration, preserving every row.
* Schema version 3 has five tables; see [database.md](database.md).
* Calendar dates are stored as fixed-width ISO text (`YYYY-MM-DD`) so SQL text
  comparisons (`BETWEEN`, `ORDER BY`) are correct.
* The database is the source of truth; the UI is rebuilt from it after writes.
* Running finish is transaction-safe and exactly-once from the app's perspective.

## Notifications and reminders

* The reminder is a local `AlarmManager` alarm plus `ReminderReceiver`; a
  `BootReceiver` restores the reminder schedule after reboot.
* The optional tracking/Running notification uses a separate low-importance channel
  (`automatic_step_tracking`) with a generic public lock-screen version.
* Notification actions are local `PendingIntent`s. No remote push or cloud service is
  involved.

## Offline behaviour

No component performs network I/O, and the manifest declares no `INTERNET` permission.
Airplane mode therefore has no effect on launching the app, entering steps, managing
workouts, changing goals, running the timer, viewing summaries or reading the database.

## Why Kotlin and Java

The codebase is mid-migration: screens are Kotlin + Compose, while the service layer
and the Goals screen are still Java.

* **Kotlin** — Compose UI, navigation, Hilt ViewModels, Room entities/DAOs and
  repositories, plus the pure, unit-tested logic:
  * `StepCountEngine` — checkpoint/delta/calibration/day-rollover rules.
  * `RunningSessionClock` and `RunningSessionController` — monotonic clock, pause/resume,
    recovery and command validation.
  * `CadenceTracker` — rolling 30-second cadence with a valid-data gate.
  * `WorkoutDuration` — exact seconds and rounded-up minutes.
  * `GoalProgressCalculator` and `ActivitySummaryCalculator` — progress and aggregates.

The pure logic is Kotlin `object`s with `@JvmStatic` methods, so the remaining Java
callers use them like static functions. JVM tests cover both the logic and, through
Robolectric + Turbine, the Onboarding/Settings flow behaviour.

Gradle note: AGP 9.x provides **built-in Kotlin**, so the project does not apply the
separate `org.jetbrains.kotlin.android` plugin; `src/main/kotlin` is added to the source
set in `app/build.gradle.kts`.

## Platform limits

Android and device makers do not guarantee indefinite foreground-service execution.
Notification permission, foreground-service start rules, force-stop, reboot and OEM
battery policies can all change the effective mode. The app reports the mode it actually
achieved and documents these limits in [limitations.md](limitations.md). It does not
claim guaranteed background tracking.
