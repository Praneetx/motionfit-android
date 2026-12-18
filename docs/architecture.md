# Architecture

Motionfit is an **offline-first** fitness tracker for Android and iOS. There is
no backend, no cloud database, no login and no `INTERNET` permission. The UI,
business logic, platform services and data all live on the device.

The implementation is the Flutter + drift app in [`flutter/`](../flutter/). The
migration record (inventory, decisions, parity) lives in
[`docs/migration/`](migration/).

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

## Platform limits

Android and device makers do not guarantee indefinite foreground-service execution.
Notification permission, foreground-service start rules, force-stop, reboot and OEM
battery policies can all change the effective mode. The app reports the mode it actually
achieved and documents these limits in [limitations.md](limitations.md). It does not
claim guaranteed background tracking.
