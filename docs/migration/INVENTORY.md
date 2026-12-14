# Migration inventory — Motionfit native Android → Flutter + drift

**Phase:** 0 (inventory only — no code changes)
**Branch:** `flutter-migration` (from `main` at `ff69356`, `2.0.0` / versionCode 2)
**Date:** 2026-12-14

This document describes the existing native Android app exactly as it is in the
repository today. Sources: all Kotlin/Java sources, manifest, resources, schema
JSON, Gradle files, CI workflow, benchmark module, tests and `docs/`, `README.md`,
`PRIVACY.md`. Where a doc is stale relative to code, the code wins and the
staleness is noted.

---

## 1. Application overview

| Item | Value |
|---|---|
| Application ID / namespace | `io.github.praneetx.motionfit` |
| Version | `versionName "2.0.0"`, `versionCode 2` |
| Platform | Android only (`minSdk 26`, `targetSdk 36`, `compileSdk 37`) |
| UI | Kotlin + Jetpack Compose (Material 3) for all screens except Goals (Java + XML) |
| DI | Hilt (`@HiltAndroidApp MotionfitApplication`, `@AndroidEntryPoint`) |
| Persistence | Room `MotionfitDatabase` v3, file `fitness_tracker.db`; plus SharedPreferences `tracking_status` |
| Background | Single foreground `Service` `ActivityTrackingService` (`foregroundServiceType="health"`), 2 receivers, shared `NotificationHelper`, `ReminderScheduler`, `StepCounterSource` |
| Network | None. No `INTERNET` permission, no network/analytics/crash/ads libraries |
| Deliberately absent | GPS/location, distance, pace, routes, calories, heart rate, accounts, sync, export, dark mode, dynamic colour, streak maths |

Manifest permissions (all): `POST_NOTIFICATIONS`, `ACTIVITY_RECOGNITION`,
`RECEIVE_BOOT_COMPLETED`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_HEALTH`.
Optional feature: `android.hardware.sensor.stepcounter` (`required="false"`).

---

## 2. Screens, routes, ViewModels, state, events, repositories

Navigation is Navigation Compose with type-safe `@Serializable` routes
(`ui/navigation/Routes.kt`) inside a single `MainActivity`. `FloatingNavBar` is
shown only on the four tab destinations `Today`, `Run`, `Workouts`, `Progress`,
`Settings` (5 tabs total; `Steps` is **not** a tab).

### 2.1 Routes

| Route | Serialized args | Screen | Shown in nav |
|---|---|---|---|
| `TodayRoute` (start) | — | Today | yes (Today) |
| `RunRoute` | `confirmStop: Boolean = false` | Run | yes (Run) |
| `WorkoutsRoute` | — | Workouts | yes (Workouts) |
| `ProgressRoute` | — | Progress | yes (Progress) |
| `SettingsRoute` | — | Settings | yes (Settings) |
| `StepsRoute` | `dateIso: String = ""` | Steps detail (pushed) | no |
| `OnboardingRoute` | — | Onboarding (first run) | no |
| `WorkoutEditRoute` | `workoutId: Long = 0L`, `dateIso: String = ""` | New/Edit workout (pushed) | no |
| `GoalsActivity` (legacy Java, not Compose NavHost) | — | Goals editor (pushed via `startActivity`) | no |

`MainActivity` intent extras (processed only on fresh launch `savedInstanceState == null`
and in `onNewIntent`), all `io.github.praneetx.motionfit.extra.*`:

| Extra | Type | Effect |
|---|---|---|
| `OPEN_RUN` | Boolean | navigate to `RunRoute(confirmStop=false)`, pop inclusive |
| `CONFIRM_STOP` | Boolean | navigate to `RunRoute(confirmStop=true)`, pop inclusive |
| `OPEN_WORKOUTS` | Boolean | navigate `WorkoutsRoute` singleTop |
| `OPEN_PROGRESS` | Boolean | navigate `ProgressRoute` singleTop |
| `OPEN_WORKOUT` | Long | navigate `WorkoutEditRoute(workoutId=…)` singleTop |

Notification intents use `OPEN_RUN` (+ `CONFIRM_STOP` for the Stop action) and the
reminder notification opens `MainActivity` plain.

`MotionfitApplication` registers `ActivityLifecycleCallbacks`: first activity
started → `ActivityTrackingService.onAppForeground(context)`; last activity stopped
→ `onAppBackground(context)`; `onCreate` ensures the tracking notification channel.

### 2.2 Today

* **Files:** `ui/screens/today/TodayScreen.kt`, `viewmodels/DashboardViewModel.kt`
* **Repositories:** `DashboardRepository` (composes `SummaryRepository.getDaySummary`,
  `GoalRepository.getGoal`, `WorkoutRepository.loadWorkouts(null,null,5)`),
  `WorkoutRepository` (delete).
* **State `DashboardViewModel.UiState`:** `loading=true`, `onboardingCompleted: Boolean? = null`,
  `dateIso: String? = null`, `data: DashboardData? = null`, `errorMessage: String? = null`.
  Exposed as `StateFlow` + `LiveData`.
* **Events:** `MutableLiveData<OperationResult?>` (`event`) for `deleteWorkout`;
  `consumeEvent()` clears it.
* **Actions:** `start(dateIso)` (checks onboarding → if not completed emits
  `onboardingCompleted=false`; else loads dashboard result), `load(dateIso)`,
  `deleteWorkout(id)` (event + reload on success).
* **Errors:** `DashboardRepository.loadResult` invalid date → `"The selected date is not valid."`;
  runtime failure → `"Could not load your activity data. Please try again."`;
  ViewModel default `"Could not load your activity data. Please try again."`.
* **UI:** date caption with prev/next chevrons, heavy title, circular “+”
  (`today_add_workout`), ink hero card with lime `StepRing` (fraction of step goal,
  800 ms fill/count-up skip at reduce-motion), hero value (`today_steps_value`),
  “of N steps”, goal-met badge, **Log steps** button (`today_log_steps`), workout
  summary card with cyan `GoalProgressBar` + time and count metrics, empty-day card
  with log action, or Recent card (5 workouts) → WorkoutEdit. Error card with Retry
  (`today_retry`). `ON_RESUME` reloads for the latest local date. Floating nav
  selected TODAY.
* **Flows out:** `onOnboardingRequired`, `onAddWorkout(dateIso)`,
  `onOpenWorkout(id)`, `onOpenSteps(dateIso)`, `onSelectTab`.

### 2.3 Run (Running)

* **Files:** `ui/screens/running/RunningScreen.kt`, `viewmodels/RunningViewModel.kt`
* **Platform dependency:** binds `ActivityTrackingService` via `ServiceConnection`
  (`LocalBinder.getService()` + `RunningListener`); calls `ActivityTrackingService.refresh(app)`.
* **Data classes:** `RunningSummary(durationMs, stepCount?)`,
  `RunningStopConfirmation(durationMs, stepCount, interrupted)`,
  `RunningScreenError(title, body)`.
* **Events `sealed RunningEvent`:** `Toast(@StringRes message)`, `AnnounceSaved`.
  `SharedFlow` extraBufferCapacity 8.
* **State `RunningUiState`:** `snapshot: RunningSnapshot` (default READY zero,
  produced by `RunningSessionController.snapshot`), `connected`, `finishing`,
  `summary: RunningSummary?`, `error: RunningScreenError?`,
  `stopConfirmation: RunningStopConfirmation?`, `discardConfirmation: Boolean`,
  `refreshToken: Int`.
* **Lifecycle:** `ON_START` bind+start ticker (1 s tick redraws while RUNNING),
  `ON_RESUME` refresh, `ON_STOP` unbind/cancel. `keepScreenOn` only when
  RUNNING && !finishing && summary==null && error==null.
* **Commands:** `startRun`, `pauseRun`/`resumeRun`, `requestStopConfirmation`
  (no save without confirm), `confirmFinish` (exactly one transaction; failure keeps
  session + shows error card), `requestDiscardConfirmation`/`confirmDiscard`,
  `resumeInterruptedRun`, `retry`, permission-change refresh.
* **Saved state:** `SavedStateHandle` keys `running_summary`,
  `running_summary_duration`, `running_summary_steps`, `running_summary_has_steps`
  so the saved summary survives process recreation.
* **UI states:** Ready → Running → Paused → Finishing (spinner hidden at reduce
  motion) → Summary, plus interrupted Recovery (Resume / Finish & save / Discard)
  and Error. Order: header, subtitle “Timer and steps only. No GPS, distance or
  pace.”, state label, ink timer card (Hero `clockText`), Start or Pause/Resume +
  Stop, Recovery card, Steps and Cadence metric cards (`—` when unavailable),
  status/permission card (sensor, activity permission, notifications,
  foreground), Finishing card, Summary card, Error card, back note. Screen
  announces status transitions and saved via `announceForAccessibility`; terminal
  summary/error card is in the normal scroll column (no smooth-scroll animation).
* **Permissions:** requests `ACTIVITY_RECOGNITION` and (SDK ≥ 33)
  `POST_NOTIFICATIONS` from the status card; notification-settings deep link
  `ACTION_APP_NOTIFICATION_SETTINGS` (`EXTRA_APP_PACKAGE`).
* **Navigation:** Back/close (`running_close`) pops or finishes the activity; the
  run stays alive in the service and a notification owns it when foreground.
* **Strings/errors** from the service via `runningErrorMessage`: NO_SESSION
  `"No run is in progress."`, ALREADY_RUNNING `"A run is already in progress."`,
  ALREADY_ACTIVE `"This run is already active."`, ALREADY_PAUSED
  `"This run is already paused."`, SESSION_INTERRUPTED `"This run was interrupted. Resume, finish or discard it."`,
  default `"The run could not be updated."`.

### 2.4 Workouts

* **Files:** `ui/screens/workouts/WorkoutsScreen.kt`, `viewmodels/WorkoutsViewModel.kt`
* **Repository:** `WorkoutRepository`.
* **State:** `loading=true`, `workouts: List<Workout>`, `errorMessage: String?`.
* **Events:** `Flow<OperationResult>` (delete result → Toast on failure).
* **Actions:** `load(typeFilter?)` cancels previous job, `reload()`, `delete(id)`
  (reloads on success). Filter kept in `rememberSaveable` (empty = All).
* **UI:** heavy title (`workouts_title`), “+” (`workouts_add`),
  `WiseDropdownField` filter (`workouts_filter`, options All + 7 types), loading/error
  card with Retry (`workouts_error_card`, `workouts_retry`), empty card with a single
  Add action (`workouts_empty`, `workouts_empty_add`), list card with `WorkoutRow`s
  (type, date, duration; Running rows use exact `mm:ss` + steps or “steps
  unavailable”; manual rows whole minutes; notes; delete button with confirm
  dialog). Reloads on `ON_RESUME`. Floating nav selected WORKOUTS.

### 2.5 New / Edit workout

* **Files:** `ui/screens/workouts/WorkoutEditScreen.kt`, `viewmodels/WorkoutEditViewModel.kt`
* **Repository:** `WorkoutRepository`.
* **State:** `loading=false`, `workout: Workout?`, `missing=false`.
* **Events:** `Flow<OperationResult>` (save/delete).
* **Actions:** `load(workoutId)`, `save(workout)` (id>0 update else insert),
  `delete(id)`.
* **UI/behaviour:** back (`workout_edit_back`), title Add/Edit workout, created/updated
  meta caption, read-only Recorded Run card when `durationSeconds != null`
  (`workout_edit_recorded_card`, duration `mm:ss`, steps or “steps unavailable”),
  Type dropdown, Date field → Android `DatePickerDialog`, Duration number field
  (digits only, max 4, positive 1..1440), Notes (max 500 chars), red Delete when
  editing with confirm dialog, pinned Save pill (`workout_edit_save`).
  **Exact-run preservation rule:** when editing an existing recorded run
  (`existing.durationSeconds != null`), if the entered whole minutes equal
  `existing.durationMinutes` keep `durationSeconds`; if changed, set
  `durationSeconds = minutes * 60`; always carry `existing.stepCount`. Manual
  workouts save NULL seconds/steps. Save guards against edit→insert while loading;
  validates ISO date. `adjustResize`.

### 2.6 Progress

* **Files:** `ui/screens/progress/ProgressScreen.kt`, `viewmodels/SummaryViewModel.kt`
* **Repositories:** `SummaryRepository.loadDailySeriesResult`, `GoalRepository.getGoal`,
  `StepsRepository.getAll`.
* **State:** `loading=true`, `series: List<DayActivity>`, `goal: FitnessGoal?`,
  `stepHistory: List<DailySteps>`, `errorMessage: String?`.
* **Actions:** `load(start, end)`; cancels previous `loadJob` so only the newest
  period publishes. Error default `"Could not load progress data. Please try again."`.
* **UI:** title, pill segmented Day/Week/Month (`progress_mode_*`),
  period label with prev/next arrows (`progress_prev`/`progress_next`, `progress_period_label`),
  loading / error card+Retry / empty card+Log steps / content:
  ink hero card with period steps, average, `WiseBarChart` with goal line and
  accessibility summary; two chart cards (minutes = cyan bars, workouts = orange
  bars); details card (best day, active days); seven-day Step history card
  (newest first, `STEP_HISTORY_LIMIT = 7`, real empty text, `View all` → Steps
  today, row click → Steps for that date). Reloads on `ON_RESUME`. Mode switch
  resets anchor to today. Floating nav selected PROGRESS.
* **Period maths:** Daily = anchor; Weekly = Mon–Sun week; Monthly = calendar month;
  computed with `DateUtils.startOfWeek/endOfWeek/startOfMonth/endOfMonth`.

### 2.7 Steps detail

* **Files:** `ui/screens/steps/StepsScreen.kt`, `viewmodels/StepsViewModel.kt`
* **Repositories:** `StepsRepository.getForDate/getAll`, `SettingsRepository.isAutoStepsEnabled`.
* **State:** `loading=true`, `selectedDate`, `selectedSteps=0`,
  `history: List<DailySteps>`, `autoStepsEnabled=false`. No events.
* **Route interaction:** resolves tracking status from `ActivityTrackingService
  .getEffectiveStatus` + `getLastStartResult` + `areTrackingNotificationsEnabled`
  + `hasStepCounter` + `hasActivityPermission`; registers a package-scoped
  `BroadcastReceiver` (`NOT_EXPORTED`) for `DAILY_STEPS_CHANGED` and
  `TRACKING_STATUS_CHANGED` to reload and bump status; `ON_RESUME` refreshes
  tracking and reloads.
* **UI:** back (`steps_back`), title, “+” (`steps_add`), selected-date hero card
  (autosize value, autosize semantics), tracking status card (`steps_tracking_card`
  status/detail + Manage tracking → Settings), history card (full history, rows,
  empty text), calibration dialog (`steps_dialog_input`, `steps_dialog_save`,
  `steps_dialog_cancel`) with helper text depending on auto on/off; calls
  `ActivityTrackingService.calibrate(context, dateIso, total)`; validates with
  `parseNonNegative(raw, MAX_STEPS)` and shows validation-specific errors; success
  Toast, reload; failure Toast, dialog stays open.
* **No floating nav.**

### 2.8 Settings

* **Files:** `ui/screens/settings/SettingsScreen.kt`, `viewmodels/SettingsViewModel.kt`
* **Repositories:** `SettingsRepository`, `DataResetRepository`,
  `RunningSessionRepository`, plus `ActivityTrackingService` / `ReminderScheduler`
  / `NotificationHelper`.
* **State:** `loading=true`, `settings: AppSettings?`.
* **Events:** `SharedFlow<OperationResult>` (extraBufferCapacity 1).
* **Actions:** `load()`, `saveReminder(enabled,hour,minute)`,
  `setAutoStepsEnabled(enabled)`, `clearAllData()` (discards running session via
  service, resets DB in one transaction, reloads).
* **Screen-local `PendingAction`:** `kind: REMINDER | AUTO_STEPS | CLEAR_DATA`,
  `enabled`, `hour`, `minute` so each event result maps back to what was requested.
* **UI:** Goals card → `GoalsActivity`; Automatic step counting card (switch
  `settings_auto_toggle`, live-region status, detail, contextual “Allow activity”
  / “Allow notifications” buttons, Battery settings link `ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`
  falling back to `ACTION_SETTINGS`, limits caption); Reminders card (switch,
  time, Change time → `TimePickerDialog`, blocked-notifications warning, Send test
  notification); Local data card (Clear all local data → confirm dialog
  `settings_clear_confirm`/`settings_clear_cancel`); footer “Everything stays on
  this device.” + `Version 2.0.0` (`settings_version`).
* **Permission flows:** `POST_NOTIFICATIONS` launcher; `ACTIVITY_RECOGNITION`
  via rationale check → request, otherwise system app-details settings;
  notification settings deep link; package-scoped `TRACKING_STATUS_CHANGED`
  receiver; `ON_RESUME` reloads.
* **Reminder actions:** schedule/cancel via `ReminderScheduler`, ensure channel,
  request notification permission if needed; Toast results.
* **Clear data sequence:** confirm → `ActivityTrackingService.stopForDataReset`
  → `viewModel.clearAllData()` → on success `ReminderScheduler.cancel`; resets DB
  + settings defaults including on-boarding false.
* **Floating nav selected SETTINGS.**

### 2.9 Onboarding

* **Files:** `ui/screens/onboarding/OnboardingScreen.kt`, `viewmodels/OnboardingViewModel.kt`
* **Repositories:** `GoalRepository`, `SettingsRepository`.
* **State:** `loading=true`, `goal: FitnessGoal?`, `autoStepsEnabled=false`.
* **Stage enum:** `GOAL`, `AUTO`, `ONBOARDING`; **Event(stage, result)** on
  `SharedFlow` (extraBufferCapacity 1).
* **Actions:** `load()`, `finish(stepGoal, minutesGoal, autoStepsEnabled)`
  saves goal → saves auto flag → sets onboarding completed, emitting stage-specific
  failures; `skip()` sets onboarding completed only.
* **UI:** single scrollable page: welcome/privacy card, goals card with step and
  minutes fields (limits 7/4 chars, `parsePositive` with max goals, supporting
  error text), automatic counting switch card + permission note, pinned
  “Save goals and continue” (`onboarding_finish`) and “Skip for now”
  (`onboarding_skip`). `adjustResize`.
* **Permissions:** only after enabling auto: requests missing
  `ACTIVITY_RECOGNITION` (+ `POST_NOTIFICATIONS` on SDK ≥ 33), then calls
  `ActivityTrackingService.refresh(context)`. Skip never resets goal values.
* **Validation:** same as Goals (`parsePositive`, max `1_000_000` steps /
  `1_440` minutes).

### 2.10 Goals (legacy Java + XML, pushed screen)

* **Files:** `activities/GoalsActivity.java`, `activities/BaseActivity.java`,
  `viewmodels/GoalsViewModel.java`, `res/layout/activity_goals.xml`,
  `utils/EdgeToEdge.java`.
* **Repositories:** `GoalRepository`, `SummaryRepository.getDaySummary(today)`.
* **State `GoalsViewModel.UiState`:** `loading=true`, `goal: FitnessGoal?`,
  `today: DaySummary(null,0,0,0)` via `StateFlow` + `LiveData`.
* **Events:** `LiveData<OperationResult?>` for `save(stepGoal, minutesGoal)`;
  success finishes the activity, failure Toasts `result.message`; `consumeEvent()`.
* **Actions:** `load()` (goal + today summary), `save(...)`.
* **Behaviour:** `STEP_INCREMENT = 500`, `MINUTE_INCREMENT = 5`. Stepper computes
  `next = max(1, min(max, readValue(input) + delta))`, writes the text and moves
  cursor to end. `readValue` = trimmed int else 0. Text watcher refreshes
  progress unless binding. Initial populate once when state has non-null goal
  (`String.valueOf` raw numbers, no grouping). Progress:
  `GoalProgressCalculator.clampedPercent(today.steps, stepGoal)` and minutes;
  percent text `goal_today_percent(formatPercent(...))` (`Today: %1$s`); steps bar
  tint `primary`, minutes bar tint `accent_cyan`. Save: `parsePositive(rawSteps,
  MAX_STEP_GOAL)` → on error `stepGoalInput.setError(goals_invalid)` and stop;
  same for minutes; else `viewModel.save`.
* **XML:** vertical `LinearLayout` on `canvas_soft`; `ScrollView` (sides
  `screen_margin`, top/bottom `spacing_xl`); circular back `ImageButton`
  (`action_back`) + title `title_goals`; step card (`bg_wise_card`, padding
  `card_padding`): label (Secondary, `labelFor`) + row [48dp minus button
  `goals_decrease_steps`, bare number input (`Inter Black 28sp`, numeric,
  `maxLength 7`, centered, minWidth 80dp), 48dp plus `goals_increase_steps`] +
  `ProgressBar` (8dp, max 100, `primary` on `canvas_soft`) + percent caption;
  minutes card (same, `maxLength 4`, `ic_minus`/`ic_add` desc
  `goals_decrease_minutes`/`goals_increase_minutes`, bar tint `accent_cyan`);
  caption `goals_caption`; pinned bottom Save `MaterialButton`
  `action_save_goals`. `adjustResize`. Edge-to-edge insets via `BaseActivity` +
  `EdgeToEdge`. Fade transition `UiAnimations.fadeTransition`.
* **Validation messages/errors:** `goals_invalid` in `setError`; repository errors
  in Toast (`Daily step goal must be greater than zero.`,
  `Daily workout goal must be greater than zero.`,
  `Could not save the goals. Please try again.`).

### 2.11 ViewModel / repository matrix

| Screen | ViewModel | State | One-shot events | Repositories / services |
|---|---|---|---|---|
| Today | `DashboardViewModel` | `StateFlow<UiState>` + LiveData | `LiveData<OperationResult?>` | `DashboardRepository`, `WorkoutRepository`, `SettingsRepository` |
| Run | `RunningViewModel` | `StateFlow<RunningUiState>` | `SharedFlow<RunningEvent>` | `ActivityTrackingService` (binder), SavedStateHandle |
| Workouts | `WorkoutsViewModel` | `StateFlow<UiState>` | `Flow<OperationResult>` | `WorkoutRepository` |
| Edit workout | `WorkoutEditViewModel` | `StateFlow<UiState>` | `Flow<OperationResult>` | `WorkoutRepository` |
| Progress | `SummaryViewModel` | `StateFlow<UiState>` | — | `SummaryRepository`, `GoalRepository`, `StepsRepository` |
| Steps | `StepsViewModel` | `StateFlow<UiState>` | — | `StepsRepository`, `SettingsRepository`, `ActivityTrackingService` static |
| Settings | `SettingsViewModel` | `StateFlow<UiState>` | `SharedFlow<OperationResult>` | `SettingsRepository`, `DataResetRepository`, `RunningSessionRepository`, `ActivityTrackingService`, `ReminderScheduler`, `NotificationHelper` |
| Onboarding | `OnboardingViewModel` | `StateFlow<UiState>` | `SharedFlow<Event>` | `GoalRepository`, `SettingsRepository`, `ActivityTrackingService` static |
| Goals | `GoalsViewModel` | LiveData/StateFlow | `LiveData<OperationResult?>` | `GoalRepository`, `SummaryRepository` |

Repositories (all under `repositories/`): `DashboardRepository`,
`DataResetRepository`, `GoalRepository`, `SettingsRepository`, `StepsRepository`,
`SummaryRepository`, `WorkoutRepository`, `RunningSessionRepository`.
`LoadResult<T>` (`success`/`data`/`errorMessage`) and `OperationResult`
(`success`/`message`) are the result wrappers; UI-facing load paths distinguish
error from empty.

---

## 3. Database

### 3.1 Configuration

* Room database class `database/MotionfitDatabase.kt`, `@Database(entities = [5],
  version = 3, exportSchema = true)`, schema JSON in
  `app/schemas/io.github.praneetx.motionfit.database.MotionfitDatabase/3.json`.
* File name `fitness_tracker.db` (`DatabaseContract.DATABASE_NAME`), standard
  app-private path (`context.getDatabasePath`).
* Builder: `Room.databaseBuilder(...).addMigrations(MIGRATION_2_3)
  .allowMainThreadQueries().addCallback(DefaultDataCallback)`.
* Rooms books: `room_master_table` (`id INTEGER PRIMARY KEY, identity_hash TEXT`,
  row `(42, '7a04fc733095f299376a3ae782a034f5')`), SQLite `user_version = 3`.
* No foreign keys. No CHECK constraints in v3 (v2→v3 rebuild removed them);
  validation lives in repositories.
* `DefaultDataCallback.onCreate`: inserts default goal row (`id=1`,
  `daily_step_goal=8000`, `daily_workout_minutes_goal=30`, `updated_at=now`) and
  five default `app_settings` rows (`INSERT OR IGNORE`).
* Test helper: `openForTest(context, databaseName)`.

### 3.2 Exact v3 schema SQL (from `3.json`)

```sql
CREATE TABLE IF NOT EXISTS `daily_steps` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `activity_date` TEXT NOT NULL, `steps` INTEGER NOT NULL DEFAULT 0, `source` TEXT NOT NULL DEFAULT 'manual', `last_raw_sensor` INTEGER, `created_at` TEXT NOT NULL, `updated_at` TEXT NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS `index_daily_steps_activity_date` ON `daily_steps` (`activity_date`);

CREATE TABLE IF NOT EXISTS `workouts` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `workout_type` TEXT NOT NULL, `workout_date` TEXT NOT NULL, `duration_minutes` INTEGER NOT NULL, `duration_seconds` INTEGER, `step_count` INTEGER, `notes` TEXT, `created_at` TEXT NOT NULL, `updated_at` TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS `index_workouts_workout_date` ON `workouts` (`workout_date`);
CREATE INDEX IF NOT EXISTS `index_workouts_workout_type` ON `workouts` (`workout_type`);

CREATE TABLE IF NOT EXISTS `fitness_goals` (`id` INTEGER NOT NULL, `daily_step_goal` INTEGER NOT NULL, `daily_workout_minutes_goal` INTEGER NOT NULL, `updated_at` TEXT NOT NULL, PRIMARY KEY(`id`));

CREATE TABLE IF NOT EXISTS `app_settings` (`setting_key` TEXT NOT NULL, `setting_value` TEXT, PRIMARY KEY(`setting_key`));

CREATE TABLE IF NOT EXISTS `running_sessions` (`id` INTEGER NOT NULL, `status` TEXT NOT NULL, `started_at` TEXT NOT NULL, `started_elapsed_ms` INTEGER NOT NULL, `accumulated_ms` INTEGER NOT NULL DEFAULT 0, `duration_ms` INTEGER NOT NULL DEFAULT 0, `last_resumed_elapsed_ms` INTEGER, `step_count` INTEGER NOT NULL DEFAULT 0, `start_raw_steps` INTEGER, `last_raw_steps` INTEGER, `boot_count` INTEGER NOT NULL DEFAULT -1, `interrupted` INTEGER NOT NULL DEFAULT 0, `created_at` TEXT NOT NULL, `updated_at` TEXT NOT NULL, PRIMARY KEY(`id`));

-- Room bookkeeping
CREATE TABLE IF NOT EXISTS room_master_table (id INTEGER PRIMARY KEY, identity_hash TEXT);
INSERT OR REPLACE INTO room_master_table (id, identity_hash) VALUES(42, '7a04fc733095f299376a3ae782a034f5');
```

`running_sessions` is a single-row table with application-enforced `id = 1`
(`RunningSession.SINGLETON_ID`); Room v3 does not enforce `id = 1` or the old
CHECK constraints.

### 3.3 Entities (Kotlin `database/Entities.kt`)

| Entity / table | Columns (name: Kotlin type, default) | Indices |
|---|---|---|
| `DailyStepsEntity` / `daily_steps` | `id: Long` PK autoGenerate; `activity_date: String`; `steps: Int = 0`; `source: String = "manual"`; `last_raw_sensor: Long?`; `created_at: String`; `updated_at: String` | unique `activity_date` (`index_daily_steps_activity_date`) |
| `WorkoutEntity` / `workouts` | `id: Long` PK autoGenerate; `workout_type: String`; `workout_date: String`; `duration_minutes: Int`; `duration_seconds: Int?`; `step_count: Int?`; `notes: String?`; `created_at: String`; `updated_at: String` | non-unique `workout_date`, `workout_type` |
| `FitnessGoalEntity` / `fitness_goals` | `id: Long = 1` PK (no autoGenerate); `daily_step_goal: Int`; `daily_workout_minutes_goal: Int`; `updated_at: String` | — |
| `AppSettingEntity` / `app_settings` | `setting_key: String` PK; `setting_value: String?` | — |
| `RunningSessionEntity` / `running_sessions` | `id: Long = 1` PK; `status: String`; `started_at: String`; `started_elapsed_ms: Long`; `accumulated_ms: Long = 0`; `duration_ms: Long = 0`; `last_resumed_elapsed_ms: Long?`; `step_count: Int = 0`; `start_raw_steps: Long?`; `last_raw_steps: Long?`; `boot_count: Int = -1`; `interrupted: Boolean = false`; `created_at: String`; `updated_at: String` | — |

### 3.4 DAO queries (`database/Daos.kt`)

`DailyStepsDao`
* `getByDate(date): DailyStepsEntity?` — `WHERE activity_date = :date LIMIT 1`
* `getAll(): List<DailyStepsEntity>` — `ORDER BY activity_date DESC`
* `getSteps(date): Int?`
* `getStepsInRange(start, end)` — `SELECT activity_date AS date, steps AS steps FROM daily_steps WHERE activity_date BETWEEN :start AND :end` (`StepDayRow(date, steps)`)

`WorkoutDao`
* `insert(entity): Long` (`OnConflictStrategy.ABORT`)
* `update(id, workoutType, workoutDate, durationMinutes, durationSeconds, stepCount, notes, updatedAt): Int` — explicit partial update by id
* `deleteById(id): Int`, `deleteAll()`, `getById(id): WorkoutEntity?`
* `minutesForDate(date): Int` — `SELECT IFNULL(SUM(duration_minutes), 0) ... WHERE workout_date = :date`
* `totalsForDate(date)` / `totalsInRange(start, end)` — `SELECT workout_date AS date, COUNT(*) AS workoutCount, IFNULL(SUM(duration_minutes), 0) AS workoutMinutes ... GROUP BY workout_date` (`WorkoutDayTotals(date, workoutCount, workoutMinutes)`)
* `query(type, date, limit)` — `WHERE (:type IS NULL OR workout_type = :type) AND (:date IS NULL OR workout_date = :date) ORDER BY workout_date DESC, id DESC LIMIT CASE WHEN :limit > 0 THEN :limit ELSE -1 END`

`FitnessGoalDao`
* `get(): FitnessGoalEntity?` — `WHERE id = 1 LIMIT 1`
* `upsert(entity)` (`REPLACE`)

`AppSettingsDao`
* `getAll(): List<AppSettingEntity>`
* `upsert(entity)` (`REPLACE`)
* `upsertAll(list)` `@Transaction`

`RunningSessionDao`
* `get(): RunningSessionEntity?` — `WHERE id = 1 LIMIT 1`
* `deleteAll()`

Repositories also use raw `SupportSQLiteDatabase` transactions for step writes
(atomic `UPDATE ... SET steps = steps + ?, last_raw_sensor = ?, source = ?,
updated_at = ? WHERE activity_date = ? AND last_raw_sensor IS NULL|=?`),
calibration/absolute writes, running-session transitions, and clear-all.

### 3.5 Migrations

* **v1 → v2** (historical, additive SQL) exists **only** in legacy
  `database/FitnessDatabaseHelper.kt` (`SQLiteOpenHelper`) and is kept for the
  v1→v2 migration test fixture. It must never open the production DB (it would
  downgrade). SQL: `ALTER TABLE daily_steps ADD last_raw_sensor INTEGER;`
  `ALTER TABLE workouts ADD duration_seconds INTEGER;`
  `ALTER TABLE workouts ADD step_count INTEGER;` `CREATE running_sessions ...`
  plus ensure defaults. V1 was never released.
* **v2 → v3** (`MotionfitMigrations.MIGRATION_2_3`): for each of the 5 tables
  create `<table>_new` with the v3 DDL (identical columns/types, no CHECK
  constraints), `INSERT INTO <table>_new SELECT ... FROM <table>`,
  `DROP TABLE <table>`, `ALTER TABLE <table>_new RENAME TO <table>`, recreate
  indexes. Preserves every row.
* Downgrade is not supported and destructive (Room fallback / helper
  `onDowngrade` drops tables).
* Test fixtures: `database/DatabaseMigrationTest.java` (legacy v1 fixture),
  `database/RoomMigration2To3Test.java` (genuine version-2 DB → v3).

### 3.6 Data contract constants (`DatabaseContract.kt`)

Settings keys and defaults: `reminder_enabled=false`, `reminder_hour=18`,
`reminder_minute=0`, `auto_steps_enabled=false`, `onboarding_completed=false`.
Default goals: `DEFAULT_STEP_GOAL = 8000`, `DEFAULT_WORKOUT_MINUTES_GOAL = 30`.
Legacy `DATABASE_VERSION = 2` constant is for the helper only.

Date formats (`DateUtils`): ISO date `uuuu-MM-dd` strict (`2026-02-30` rejected);
timestamp `yyyy-MM-dd'T'HH:mm:ss`; display `EEE, dd MMM yyyy`; month `MMMM yyyy`;
short day `dd MMM`; weekday `EEE`; range `dd MMM - dd MMM, yyyy` — all
`Locale.ENGLISH`, device default time zone.

`daily_steps.source` values: `manual`, `sensor`, `sensor_adjusted`.
`app_settings.setting_value`: `"true"`/`"false"` strings, numbers as strings.

---

## 4. Business logic, utils and models

### 4.1 Models (`models/`)

* `AppSettings(isReminderEnabled=false, reminderHour=0, reminderMinute=0, isAutoStepsEnabled=false, isOnboardingCompleted=false)`
* `DailySteps(activityDate?, steps=0, source?)` + `id`, `lastRawSensor?`, `createdAt?`, `updatedAt?`; `SOURCE_MANUAL/SOURCE_SENSOR/SOURCE_SENSOR_ADJUSTED`
* `DashboardData(dateIso, steps, workoutCount, workoutMinutes, stepGoal, workoutMinutesGoal, recentWorkouts)`
* `DaySummary(dateIso?, steps, workoutCount, workoutMinutes)`
* `FitnessGoal(dailyStepGoal=0, dailyWorkoutMinutesGoal=0)` + `id`, `updatedAt?`
* `RunningSession(id=1, status: RunningStatus?, startedAt?, startedElapsedMs, accumulatedMs, durationMs, lastResumedElapsedMs?, stepCount, startRawSteps?, lastRawSteps?, bootCount=-1, isInterrupted=false, createdAt?, updatedAt?, SINGLETON_ID=1L)`
* `Workout(workoutType?, workoutDate?, durationMinutes=0, notes?)` + `id`, `durationSeconds?`, `stepCount?`, `createdAt?`, `updatedAt?`; `Workout.TYPES = ["Walking","Running","Yoga","Strength Training","Stretching","Cycling","Other"]`

No calories, distance, pace, route, location or streak fields exist.

### 4.2 Pure logic (`logic/`) — exact rules

**`StepCountEngine`** (enum `StepSource` wire values `manual`/`sensor`/`sensor_adjusted`,
unknown → `MANUAL`; `StepWriteMode { NONE, DELTA, ABSOLUTE }`;
`StepDayState(dateIso, steps, lastRawSensor?, source)`; `StepUpdate(state, writeMode,
stepsDelta, expectedLastRawSensor, dayChanged, resetDetected, sourceChanged)`).
`applyReading(previous, raw, todayIso, carryPreviousCheckpoint=false)`:
no previous → new day `(todayIso, 0, raw, SENSOR)` ABSOLUTE dayChanged=true.
Date changed → carry checkpoint only if flag && checkpoint != null && todayIso >
previous.date && raw >= checkpoint → `steps = raw - checkpoint`, else 0; ABSOLUTE;
dayChanged=true; sourceChanged if prev source wasn't SENSOR.
Checkpoint null → keep total, checkpoint=raw, source=SENSOR_ADJUSTED, DELTA 0,
expected null.
raw < checkpoint → keep total, checkpoint=raw, DELTA 0, expected=old checkpoint,
resetDetected.
raw == checkpoint → NONE.
raw > checkpoint → add delta saturating at `Int.MAX_VALUE`; source MANUAL →
SENSOR_ADJUSTED else unchanged; DELTA applied, expected=old checkpoint.
`calibrate(previous, total, rawNow?, todayIso)`: total ≥ 0, rawNow ≥ 0; source =
rawNow==null ? MANUAL : SENSOR_ADJUSTED; sameDay = prev.date == today; state =
(todayIso, safeTotal, safeRaw, source); ABSOLUTE; expected = sameDay ?
prev.lastRawSensor : null; dayChanged = !sameDay; sourceChanged.

**`CadenceTracker`** (window 30 000 ms, minimum window 5 000 ms, minimum samples 2).
`reset()`; `onReading(rawSteps, nowMs)` (clamp ≥0; first reading sets baseline →
null; raw < previous → reset + new baseline; delta > 0 records a sample; returns
`cadenceAt`); `cadenceAt(nowMs)` null until firstReading set, `now ≥ first`,
`now - first ≥ 5000`, samples ≥ 2; prunes older than `now - 30000`; windowStart =
max(first, now - 30000); returns `round(stepsInWindow * 60000 / durationMs)`.
Gives 0 after 30 s with no new steps; reset on pause/resume.

**`TrackingModeResolver`** — `TrackingMode { OFF, ACTIVE, APP_OPEN_ONLY, UNAVAILABLE }`,
`TrackingStartResult { NOT_ATTEMPTED, STARTED, REJECTED }`.
`resolve(autoOptsEnabled, sensorAvailable, activityPermissionGranted,
notificationsAllowed, startResult)`: !auto → OFF; !sensor || !activity →
UNAVAILABLE; !notifications → APP_OPEN_ONLY; STARTED → ACTIVE; else APP_OPEN_ONLY.

**`ActivitySummaryCalculator`** — `zeroFill(dates, recorded)`; `totalSteps`,
`totalMinutes`, `totalWorkouts`; `averageSteps`/`averageMinutes = roundToInt(total /
days.size)` (0 for empty); `bestStepDay = maxByOrNull(steps)` (ties keep earliest,
null allowed); `activeDays = count(steps > 0 || workoutCount > 0)`.
`DayActivity(dateIso, steps, workoutMinutes, workoutCount)`.

**`GoalProgressCalculator`** — `percent(actual, goal)` (goal ≤ 0 → 0.0; negative
actual → 0; may exceed 100); `roundedPercent`; `clampedPercent` 0..100; `fraction`
0..1 Float; `isReached = goal > 0 && actual >= goal`; `formatPercent =
String.format(Locale.US, "%.1f%%", percent)`.

**`RunningSessionClock`** — `RunningStatus { ACTIVE, PAUSED }`,
`RunningClockState(status, startedElapsedMs, accumulatedMs, lastResumedElapsedMs?,
durationMs)`. `start(nowMs)`; `snapshot(state, nowMs)` (PAUSED → accumulated;
elapsed = max(0, now - lastResumed); overflow-safe add); `pause`; `resume`;
`finish = snapshot`; `recover(state, nowMs, sameBoot)` (same boot → snapshot;
different boot → frozen PAUSED at persisted `durationMs`).

**`RunningSessionController`** — `RunningSessionState { NONE, ACTIVE, PAUSED, INTERRUPTED }`,
`RunningCommand { START, PAUSE, RESUME, FINISH, DISCARD }`,
`RunningCommandError { NONE, NO_SESSION, ALREADY_RUNNING, ALREADY_ACTIVE,
ALREADY_PAUSED, SESSION_INTERRUPTED }`, `RunningCommandValidation(isAllowed, error)`.
`stateOf(hasSession, status, interrupted)`; `validate(command, state)`
(NONE: START ok else NO_SESSION; START→ALREADY_RUNNING; PAUSE: ACTIVE ok /
PAUSED ALREADY_PAUSED / INTERRUPTED SESSION_INTERRUPTED; RESUME: ACTIVE
ALREADY_ACTIVE else ok; FINISH/DISCARD require session else NO_SESSION).
`RunningSnapshotStatus { READY, RUNNING, PAUSED, INTERRUPTED }`;
`RunningSnapshot(status, durationMs, stepCount?, cadence?, sensorAvailable,
foregroundTracking, notificationsAllowed, startedAt?)`; `snapshot(...)`: no clock
→ READY zero; interrupted → INTERRUPTED frozen duration; cadence only while
RUNNING.

**`WorkoutDuration`** — `seconds(durationMs)`: ≤ 0 → 1 else
`roundToInt(ms / 1000.0).coerceAtLeast(1)`; `minutes(durationSeconds)`: ≤ 0 → 1
else `ceil(sec / 60.0)` capped `Int.MAX_VALUE`.

### 4.3 Utils (`utils/`)

**`DateUtils`** — patterns above; `todayIso()`, `nowTimestamp()`,
`isValidIsoDate(raw?)` (strict `uuuu-MM-dd`), `parseIsoDate(raw)`,
`formatForDisplay(raw?)` (fallback raw or `""`), `shortDay`, `weekdayShort`
(fallback `""`), `startOfWeek` (previousOrSame Monday), `endOfWeek` (nextOrSame
Sunday), `startOfMonth`, `endOfMonth`, `isoDatesBetween` (inclusive),
`formatRange` `"dd MMM - dd MMM, yyyy"`, `formatMonth` `MMMM yyyy`. Device
default zone.

**`FormatUtils`** — `intText`/`longText` (`NumberFormat.getIntegerInstance(
Locale.getDefault())` localized grouping), `timeText` `%02d:%02d`,
`clockText(ms)` complete seconds, negative → 0, `mm:ss` or `h:mm:ss` when hours
> 0, `durationSpokenText` e.g. `"12 minutes 5 seconds"` (hours/minutes/seconds
with singular/plural, minutes included when hours > 0, seconds always).
**No dedicated unit test class for `FormatUtils` in the repo** (indirect only).

**`LoadResult<T>`** — `success(data)`, `error(message)`, `isSuccess()`.
**`OperationResult`** — `ok()`, `ok(message)`, `error(message)`.

**`ValidationUtils`** — `ValidationError { NONE, EMPTY, NOT_A_NUMBER, NEGATIVE,
ZERO_NOT_ALLOWED, TOO_LARGE }`; `ParsedInt(value, error)`.
Limits: `MAX_STEPS = 1_000_000`, `MAX_MINUTES = 1_440`, `MAX_STEP_GOAL =
1_000_000`, `MAX_MINUTES_GOAL = 1_440`.
`parseNonNegative(raw?, max)`: trim; empty → EMPTY; leading `-` + digits →
NEGATIVE; non-digits → NOT_A_NUMBER; overflow or > max → TOO_LARGE.
`parsePositive` = non-negative then 0 → ZERO_NOT_ALLOWED.

**`UiAnimations.java`** — `isReduceMotion()` via
`Settings.Global.ANIMATOR_DURATION_SCALE == 0f`; `countUp` (800 ms decelerate,
skipped if reduce motion or equal); `fadeTransition` (`fade_in`/`fade_out`, skipped
at reduce motion).

**`EdgeToEdge.java` / `BaseActivity.java`** — legacy Goals/BaseActivity
edge-to-edge: `setDecorFitsSystemWindows(false)`, light bars, transparent bars
pre-35, `navigationBarContrastEnforced(false)` Q+, root padding base + system
bars/cutout left/top/right and bottom = max(bars, ime).

### 4.4 Repository rules and error strings

* **`StepsRepository`** — singleton. `saveDailySteps(date, steps, source)`:
  negative → `"Step total cannot be negative."`; invalid date → `"The selected
  date is not valid."`; blank source → `manual`; transaction updates or inserts
  with `CONFLICT_IGNORE`; clears `last_raw_sensor`. `saveManualTotal` uses
  `SOURCE_MANUAL`. `applySensorReading(date, raw[, loaded])` and
  `applyContinuousSensorReading(date, raw, prevDate, prevCheckpoint)` retry up to
  5 times on checkpoint conflict (reload + recompute), else `"The step record
  changed while saving. Please try again."`; SQLite failure `"Could not apply the
  step reading. Please try again."`. `calibrate(date, total[, rawNow])` same
  retry, errors `"Step total cannot be negative."`,
  `"The selected date is not valid."`,
  `"The step record changed while saving. Please try again."`,
  `"Could not save the step total. Please try again."`. `getAll` best-effort;
  `deleteAll` error `"Could not delete step records."`.
* **`RunningSessionRepository`** — singleton row id 1. `start(startedAt,
  startedElapsedMs, bootCount, startRawSteps)`: validates timestamp, elapsed ≥ 0
  (`"The run start time is invalid."`), raw ≥ 0 (`"Step count cannot be
  negative."`); existing row → `"A run is already in progress."`; else insert
  active row; failure `"Could not start the run. Please try again."`.
  `getSession`; `pause(now)`/`resume(now)` transition clock (resume clears
  `interrupted`), missing → `"No run is in progress."`, failure `"Could not
  update the run. Please try again."`; `update(now, stepCount, lastRawSteps)`
  persists snapshot; `markInterrupted(now)`; `markInterruptedAfterReboot()`
  (frozen via `clock.recover(..., false)`, interrupted=1, no downtime added);
  `initializeStepBaseline(startRawSteps)` only if null; `finish(now[,
  stepCount])` single transaction: absent → `"This run has already finished."`;
  workout date = `startedAt.substring(0, 10)`; `durationSeconds =
  WorkoutDuration.seconds`, `durationMinutes = WorkoutDuration.minutes`; steps
  = null if `startRawSteps == null` else `max(0, liveStepCount ?: session.stepCount)`;
  insert workout type `"Running"`, delete session (must affect 1 row); SQLite
  failure → `"Could not save the run. Please try again."` session kept;
  `discard()` error `"Could not discard the run. Please try again."`; status
  read `"active"` else PAUSED.
* **`WorkoutRepository`** — insert/update validation messages: `"The workout
  details are missing."`, `"Please choose a workout type."`, `"Please choose a
  valid workout date."`, `"Duration must be a positive number of minutes."`,
  `"Exact duration must be a positive number of seconds."`, `"Step count cannot
  be negative."`; insert trims type, trims notes blank → null, sets
  created/updated; error `"Could not save the workout. Please try again."`;
  update requires id > 0, 0 rows → `"This workout could not be found."`, error
  `"Could not update the workout. Please try again."`; delete 0 rows → same not
  found, error `"Could not delete the workout. Please try again."`; deleteAll
  error `"Could not delete workout records."`; load error `"Could not load
  workouts. Please try again."`; filters blank → null.
* **`GoalRepository`** — `getGoal()` falls back to `FitnessGoal(8000, 30)`;
  `saveGoal` rejects ≤ 0 with `"Daily step goal must be greater than zero."` /
  `"Daily workout goal must be greater than zero."`, upsert id=1, error
  `"Could not save the goals. Please try again."`; `resetToDefaults()`.
* **`SettingsRepository`** — defaults above; parses booleans with
  `"true".equals(value, ignoreCase=true)`, hour/minute parsed and clamped,
  invalid ignored, unknown keys ignored. `saveReminder` validates hour 0..23
  (`"Reminder hour must be between 0 and 23."`) and minute 0..59 (`"Reminder
  minute must be between 0 and 59."`), `upsertAll` 3 keys, error `"Could not save
  reminder settings. Please try again."`. `setAutoStepsEnabled`,
  `setOnboardingCompleted`, `saveBooleanSetting` error `"Could not save settings.
  Please try again."`.
* **`SummaryRepository`** — `getDaySummary` catches SQLiteException → zeros;
  invalid date → `DaySummary(dateIso, 0,0,0)`; `getDailySeries` zero-filled
  best-effort; `loadDailySeriesResult` success zero-filled or error `"Could not
  load progress data. Please try again."`; `loadRecorded` merges steps +
  workout totals per date (HashMap date → [steps, minutes, count]).
* **`DashboardRepository`** — `loadResult(dateIso)`: invalid date error, else
  composes day summary + goal + recent 5 workouts; RuntimeException logged, error
  `"Could not load your activity data. Please try again."`; legacy `load` returns
  null on failure.
* **`DataResetRepository.clearAllData()`** — one transaction on raw
  `SupportSQLiteDatabase`: delete `running_sessions`, `daily_steps`, `workouts`;
  reset goal id=1 (8000/30/now, insert if missing); upsert 5 default settings
  rows; SQLiteException → `"Could not clear the local data. Please try again."`.

### 4.5 Tests covering the logic

JVM tests (`app/src/test/java/io/github/praneetx/motionfit/`) — `docs/testing.md`
current status (2026-12-05) states **102 tests, 0 failures, 13 classes**:

| Class | Tests | Covers |
|---|---|---|
| `logic.ActivitySummaryCalculatorTest` | 7 | zero-fill order, totals, averages, best day, active days, empty |
| `logic.CadenceTrackerTest` | 9 | first reading, insufficient data, 5 s minimum, 30 s decay, duplicate, reset, epoch reset, pruning |
| `logic.GoalProgressCalculatorTest` | 10 | percent, zero goal, >100%, negatives, clamped, rounding, fraction, reached, formatting |
| `logic.RunningSessionClockTest` | 9 | start, snapshot, pause, resume, idempotence, finish, same/different boot recovery, negative guard |
| `logic.RunningSessionControllerTest` | 9 | command validation, error codes, snapshot states |
| `logic.StepCountEngineTest` | 21 | first reading, deltas, duplicate, decrease/reboot, stale checkpoint, midnight carry/no carry, manual row adj., calibration, source transitions, clamping, overflow, wire round-trip |
| `logic.TrackingModeResolverTest` | 8 | OFF/ACTIVE/APP_OPEN_ONLY/UNAVAILABLE precedence |
| `logic.WorkoutDurationTest` | 3 | seconds min/round, minutes round-up |
| `utils.DateUtilsTest` | 8 | format validity, strict dates, week/month boundaries, ranges, display |
| `utils.LoadResultTest` | 2 | success/error shapes |
| `utils.ValidationUtilsTest` | 9 | non-negative/positive parsing, trim, empty, negative, malformed, too large, zero |
| `viewmodels.OnboardingViewModelTest` | 3 | Robolectric in-memory Room + Turbine: defaults, skip, finish |
| `viewmodels.SettingsViewModelTest` | 4 | load defaults, save reminder, auto flag, clear data |

**Not unit-tested directly:** `FormatUtils` (clock/int/spoken duration — covered
only indirectly), `EdgeToEdge`/`UiAnimations`, `DashboardViewModel`,
`WorkoutsViewModel`, `WorkoutEditViewModel`, `SummaryViewModel`,
`StepsViewModel`, `RunningViewModel`, `GoalsViewModel`, and repositories (covered
by instrumented tests only when those run).

Instrumented/repository test classes present under `app/src/androidTest/java/...`
(24 files, sources inspected; **not run on this branch** — see §8):
`DatabaseInstrumentedTest`, `database/DatabaseMigrationTest`,
`database/RoomMigration2To3Test`, `NavigationTest`, `OnboardingTest`,
`ProgressScreenTest`, `TodayScreenTest`, `TodayLayoutTest`, `StepsScreenTest`,
`WorkoutsScreenTest`, `RunningScreenTest`, `RunningLayoutTest`,
`WorkoutRunningMetadataTest`, `SettingsScreenTest`, `UiAccessibilityTest`,
`repositories/DashboardRepositoryTest`, `repositories/RunningSessionRepositoryTest`,
`repositories/SettingsRepositoryTest`, `repositories/StepsRepositoryTest`,
`repositories/SummaryRepositoryResultTest`,
`repositories/WorkoutRepositoryResultTest`,
`repositories/WorkoutRepositoryTest`, `services/RunningServiceBindingTest`,
`services/TrackingServiceBindingTest`.

---

## 5. Platform: services, receivers, notifications, permissions

### 5.1 Manifest components

| Component | Exported | Details |
|---|---|---|
| `.MotionfitApplication` | — | `allowBackup="true"`, `icon/roundIcon` mipmaps, `label app_name`, `theme Theme.Motionfit` |
| `.activities.MainActivity` | true | MAIN/LAUNCHER, `windowSoftInputMode="adjustResize"` |
| `.activities.GoalsActivity` | false | label `title_goals`, `adjustResize` |
| `.services.ReminderReceiver` | false | BroadcastReceiver |
| `.services.ActivityTrackingService` | false | `foregroundServiceType="health"`, `stopWithTask="false"` |
| `.services.BootReceiver` | false | filter `android.intent.action.BOOT_COMPLETED` |
| `<profileable android:shell="true"/>` | — | API 29+ profiling |

`uses-feature android.hardware.sensor.stepcounter required="false"`.

Permissions: `POST_NOTIFICATIONS`, `ACTIVITY_RECOGNITION`,
`RECEIVE_BOOT_COMPLETED`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_HEALTH`.
Explicitly no `INTERNET`, no location, no `WAKE_LOCK`, no
`SCHEDULE_EXACT_ALARM`, no `BODY_SENSORS`.

### 5.2 `ActivityTrackingService` (single owner of daily steps + Running)

Kotlin `@AndroidEntryPoint Service`, injected `SettingsRepository`,
`StepsRepository`, `RunningSessionRepository`, plus `StepCounterSource`.
`LocalBinder.getService()`, listener `RunningListener.onRunningUpdate(snapshot)`,
main-thread `Handler`. `companion` has `@Volatile activeInstance`, `@Volatile
appIsVisible`.

**Actions (`io.github.praneetx.motionfit.action.*`):** `START_TRACKING`,
`APP_OPEN_TRACKING`, `APP_BACKGROUND_TRACKING`, `STOP_TRACKING`, `PAUSE_RUN`,
`RESUME_RUN`, `RUN_KEEP_ALIVE`; broadcast outputs `DAILY_STEPS_CHANGED`,
`TRACKING_STATUS_CHANGED`, `RUNNING_STATUS_CHANGED` (package-scoped).
**Extras:** `io.github.praneetx.motionfit.extra.TEST_MODE`,
`io.github.praneetx.motionfit.extra.APP_VISIBLE`.

**Constants:** `PERSIST_INTERVAL_MS = 5_000`, `RETRY_INTERVAL_MS = 30_000`,
`DAILY_NOTIFICATION_REFRESH_INTERVAL_MS = 60_000`,
`RUN_NOTIFICATION_REFRESH_INTERVAL_MS = 10_000`; SharedPreferences
`"tracking_status"` key `"start_result"` stores `TrackingStartResult.name`.

**Lifecycle/state machine:**
* `onCreate`: sets `activeInstance`, creates `StepCounterSource`, loads running
  session (`loadRunningSession`: if boot count differs → `markInterruptedAfterReboot`).
* `onStartCommand`: `STOP` → sync; `APP_BACKGROUND` → `handleAppBackground`;
  `APP_OPEN` → `appVisible = appIsVisible`, sync; `PAUSE_RUN`/`RESUME_RUN` →
  `pauseRun()`/`resumeRun()`; `RUN_KEEP_ALIVE` → sync(true); default intent →
  `appVisible = extra APP_VISIBLE && appIsVisible`, sync(true). Returns
  `START_STICKY` when foreground started, else `START_NOT_STICKY`.
* `syncTracking(allowForeground)`: no-op in test mode; reloads settings;
  `activityGranted = Build < Q || ACTIVITY_RECOGNITION granted`;
  `notificationsAllowed = NotificationHelper.areTrackingNotificationsEnabled`;
  `dailyEligible = auto && sensor && activity`;
  `runActive = session != null && !isInterrupted`;
  `foregroundWanted = dailyEligible || (runActive && activityGranted)`.
  If neither daily nor run → stop + `NOT_ATTEMPTED`; if foreground allowed &&
  notifications allowed && wanted → `startForegroundSafely` (on API ≥ 34
  `startForeground(id, notification, FOREGROUND_SERVICE_TYPE_HEALTH)`, else 2-arg;
  `RuntimeException` → fall back); if already foreground refresh notification;
  otherwise stop foreground. `mayRunNow = foregroundStarted || appVisible`;
  else stop tracking. Starts/stops sensor:
  `dailyEligible || (runActive && sensorPresent && activityGranted)`; sensor
  failure without run → `REJECTED` + stop; failure while foreground start
  → `REJECTED` + `fallBackToAppVisible` (persist pending, stop foreground,
  stop sensor, stop self, if app visible retry 400 ms later via
  `ACTION_APP_OPEN`).
* `handleAppBackground`: `appVisible = false`; if foreground started, keep going
  and broadcast; else persist + stop tracking (Running session never discarded).
* `onTaskRemoved`: stop if not foreground. `onDestroy`: persist pending unless
  suppressed, stop sensor, stop foreground, clear instance, broadcasts.
* Sensor: `StepCounterSource` registers `Sensor.TYPE_STEP_COUNTER` with
  `SENSOR_DELAY_NORMAL`. `handleRawReading(raw)` ignores when not registered or
  not foreground-visible; updates `latestRaw`; if auto & activity permission sets
  `pendingRaw`/`pendingDateIso=todayIso` and schedules persistence; always
  `handleRunningRaw(raw, now)`.
* Running raw handling: first raw after start → `initializeStepBaseline(raw)`
  (no past steps counted); if raw < `runningStartRaw` → epoch lost, freeze
  steps, reset cadence, timer continues; else `steps = min(Int.MAX,
  max(0, raw - startRaw))`, never decreasing, update cadence while ACTIVE,
  notify + notification refresh throttle.
* Persistence: throttled to every 5 s (`schedulePersistence`), retry every 30 s
  on failure; `persistPendingState` applies daily reading via
  `StepsRepository.applyContinuousSensorReading` when date advanced over a known
  applied checkpoint, else `applySensorReading`; persists Running step snapshot
  via `RunningSessionRepository.update`; broadcasts steps change, refreshes
  notification.
* `calibrate(dateIso?, total)`: if today and sensor registered and `latestRaw !=
  null`, clears pending and passes `rawNow = latestRaw`; updates applied
  checkpoint on success; broadcasts steps change. Static `calibrate(context, …)`
  routes to active instance if present, else repository directly with raw null.
* Running commands (synchronized, validated by `RunningSessionController`):
  `startRun()` (repo `start(nowTimestamp, elapsedRealtime, bootCount,
  startRaw = sensorRegistered ? latestRaw : null)`, reset cadence, keep-alive
  `startService(ACTION_RUN_KEEP_ALIVE)`), `pauseRun()` (persist progress first;
  failure `"Could not save the latest run steps. Please try again."`),
  `resumeRun()`, `requestFinishSnapshot()`, `finishRun()` (clock finish, saves
  `step_count` null if `startRawSteps == null`; stores
  `lastFinishedDurationMs`/`lastFinishedStepCount`), `discardRun()`,
  `getRunningSnapshot()` (cadence only when ACTIVE and not interrupted; sensor
  available = activity permission && source available && !registrationFailed;
  steps null if no start raw), `addRunningListener`/`removeRunningListener`.
* Notification refresh throttles: 10 s while Running notification active, 60 s
  for daily tracking. `ensureForegroundStillVisible`: if notifications became
  blocked, stop foreground, downgrade status, stop when background.
* `getEffectiveStatus(context)`: resolves `TrackingModeResolver` using settings +
  sensor + activity permission + notifications + effective start result
  (downgrades STARTED to NOT_ATTEMPTED when not foreground). `getLastStartResult`
  returns active or stored result (STARTED → NOT_ATTEMPTED when no instance).
* Static entry points: `onAppForeground(context)`, `onAppBackground(context)`,
  `refresh(context)`, `requestStart(context, appVisible, allowAppVisibleFallback)`,
  `startFromBoot(context)` (only if auto + sensor + activity + notifications;
  `ACTION_START` with `APP_VISIBLE=false`), `calibrate`, `stop`,
  `stopForDataReset` (discard pending + stop), `hasActivityPermission`,
  `hasStepCounter`, `currentBootCount` (`Settings.Global.BOOT_COUNT`, -1 on
  failure), broadcast/SharedPreferences helpers, `runningErrorMessage`.
* Test-only hooks (require `EXTRA_TEST_MODE=true`): `applyReadingForTest`,
  `setTestClockForTest`, `applyRunningRawForTest`.

### 5.3 Notifications (`NotificationHelper.kt`)

* **Channels:** `activity_reminders` (id `1001`, IMPORTANCE_DEFAULT, name
  `notification_channel_name`, description `notification_channel_desc`);
  `automatic_step_tracking` (id `1002`, IMPORTANCE_LOW, no sound, no vibration,
  no badge, lock-screen `VISIBILITY_PRIVATE`).
* **Reminder** (`showReminder(context, isTest)`): immutable PendingIntent to
  `MainActivity` (NEW_TASK|CLEAR_TOP, req 0), title/text from
  `notification_title`/`notification_text` (or `notification_test_*`), BigText,
  auto-cancel; checks `areNotificationsEnabled`, catches `SecurityException`.
* **Tracking notification:** ongoing, onlyAlertOnce, silent, `showWhen=false`,
  `VISIBILITY_PRIVATE` with generic public version
  (`tracking_notification_public_title/text`), content intent to MainActivity,
  category SERVICE, priority LOW, channel 1002. Strings
  `tracking_notification_title/text` + `tracking_notification_channel_name/desc`.
* **Running notification** (`buildRunningNotification(context, durationMs,
  stepCount: Int?, paused)`): content intent MainActivity with
  `EXTRA_OPEN_RUN=true` (req 10); action Pause/Resume sends service action
  `ACTION_PAUSE_RUN`/`ACTION_RESUME_RUN` (req 202/201, `PendingIntent.getService`);
  action Stop opens MainActivity with `EXTRA_OPEN_RUN=true` +
  `EXTRA_CONFIRM_STOP=true` (req 203) — never saves directly. Text:
  `running_notification_metrics` (`clockText` + `intText(steps)`) or
  `running_notification_steps_unknown` (clock only, when no sensor), paused wraps
  `running_notification_paused_text`; title `running_notification_title` /
  `running_notification_title_paused`; actions `action_pause_run`/`action_resume_run`
  with `ic_pause`/`ic_play`, `action_stop_run` with `ic_delete`.
* `areTrackingNotificationsEnabled(context)`: API ≥ 33 requires
  `POST_NOTIFICATIONS` granted; `NotificationManagerCompat.areNotificationsEnabled`;
  channel missing or importance != NONE.

### 5.4 `ReminderScheduler`, `ReminderReceiver`, `BootReceiver`, `StepCounterSource`

* **`ReminderScheduler`** — action `io.github.praneetx.motionfit.action.REMINDER`,
  request code 2001; `schedule(context, hour, minute)` computes next occurrence
  with `Calendar` (today at hour:minute:00; if ≤ now add one day);
  `alarmManager.setAndAllowWhileIdle(RTC_WAKEUP, triggerAt, pendingIntent)`
  (inexact, no exact-alarm permission); `cancel(context)`.
* **`ReminderReceiver.onReceive`** — reads settings via
  `AppRepositoriesEntryPoint`; if disabled return; `showReminder(false)`; then
  reschedules itself for next day.
* **`BootReceiver.onReceive`** — on `ACTION_BOOT_COMPLETED`: if reminder enabled
  reschedule; always `runningSessionRepository().markInterruptedAfterReboot()`;
  if auto steps enabled `ActivityTrackingService.startFromBoot(context)`.
* **`StepCounterSource`** — wraps `SensorManager.getDefaultSensor(TYPE_STEP_COUNTER)`;
  `isAvailable()`, `isRunning()`, `start(listener?)` registers with
  `SENSOR_DELAY_NORMAL`, notifies `onUnavailable()` on failure; `stop()`
  unregisters; `onSensorChanged` rounds `max(0, Math.round(values[0]))` and
  delivers `onRawReading(raw)`; `onAccuracyChanged` no-op.

### 5.5 DI (`di/`)

`DatabaseModule` provides singleton `MotionfitDatabase` and 5 DAOs;
`AppRepositoriesEntryPoint` (`@EntryPoint @InstallIn(SingletonComponent)`)
exposes `settingsRepository()`, `stepsRepository()`, `runningSessionRepository()`
for receivers/service static calls; `from(context)`.

---

## 6. Design system and resources

### 6.1 Colour tokens (`res/values/colors.xml`, `ui/theme/Color.kt`)

`primary #9FE870`, `on_primary #0E0F0C`, `primary_active #CDFFAD`,
`primary_neutral #C5EDAB`, `primary_pale #E2F6D5`, `canvas #FFFFFF`,
`canvas_soft #E8EBE6`, `ink #0E0F0C`, `ink_deep #163300`, `body #454745`,
`mute #5F615F`, `positive #2EAD4B`, `positive_deep #054D28`,
`warning #FFD11A`, `warning_deep #B86700`, `warning_content #4A3B1C`,
`negative #D03238`, `negative_deep #A72027`, `negative_darkest #A7000D`,
`negative_bg #320707`, `accent_orange #B85F14`, `accent_cyan #0B7FA6`,
`ring_track #5A7046`, `white #FFFFFF`, `black #000000`, `transparent`,
`nav_inactive #B3FFFFFF`. Legacy aliases map to the new tokens.

Light-only theme (`Theme.Material3.Light.NoActionBar`); **no dark palette, no
dynamic colour**. Cyan (`workoutMinutes`) and orange (`workoutCount`) used only in
charts/progress bars, never buttons/nav. Success uses `positive`, never lime.

### 6.2 Typography

Bundled Inter (`res/font/inter_regular.ttf` 400, `inter_semibold.ttf` 600,
`inter_black.ttf` 900) — fully offline. Styles (`styles.xml` + `ui/theme/Type.kt`):

| Style | Size/weight/colour | Notes |
|---|---|---|
| Hero | 64sp Inter Black, ink (`-0.02`, tabular) | `.OnDark` primary |
| ScreenTitle | 32sp Inter Black ink | accessibility heading v28 |
| SectionTitle | 24sp Inter SemiBold ink | heading v28 |
| AppBarTitle | 16sp SemiBold ink | |
| Body / BodyOnCard | 16sp Regular body / ink | |
| BodyStrong | 16sp SemiBold ink | |
| Secondary | 14sp Regular body | |
| Caption | 12sp Regular mute | `.OnDark` canvas_soft |
| Metric | 16sp SemiBold ink tabular | |
| MetricLarge | 24sp Black ink tabular | |
| Label | 14sp SemiBold ink | |
| Button | 16sp SemiBold (on primary for primary) | 48dp min height, 24dp radius, 24/12 padding, no caps/letter spacing, elevation 0 |
| NavLabel | 12sp SemiBold autosize 11–12sp (Compose 9–12sp) | one line, ellipsize |
| BareNumberInput | 28sp Black ink tabular, centered, minWidth 80dp | Goals editor |
| DialogTitle / dialog body | 24sp SemiBold / 16sp Regular | |
| M3 slot mapping (Compose) | displayLarge=Hero, displayMedium=Hero 40, displaySmall/headlineLarge=ScreenTitle, headlineMedium/titleLarge=SectionTitle, headlineSmall=SectionTitle 22, titleMedium=BodyStrong 18, titleSmall=AppBarTitle, bodyLarge=Body, bodyMedium=Secondary, bodySmall=Caption, labelLarge=Button, labelMedium=Label, labelSmall=Label 12 | |

### 6.3 Spacing, shape, elevation

Spacing (`dimens.xml` / `WiseDimens`): 4dp grid — `spacing_xxs 2`, `xs 4`,
`sm 8`, `md 12`, `lg 16`, `xl 24`, `2xl 32`, `3xl 48`; `screen_margin 16`,
`card_padding 24`, `touch_min 48`, `row_height 60`, `hairline 1`,
`input_focus_stroke 2`, `ring_size 228`, `ring_stroke 10`,
`ring_value_width 180`, `chart_height 160`, `chart_height_small 96`,
`progress_bar_height 8`, `icon_button_small 48`, `nav_height 64`,
`nav_margin_side 20`, `nav_margin_bottom 16`, `nav_icon 24`,
`nav_content_padding 104`. Legacy aliases: `spacing_s 8`, `spacing_m 16`,
`spacing_l 24`, `card_corner 24`, `card_elevation 0`, `top_bar_height 56`,
`text_display 40`, `text_headline 22`, `text_title 18`, `text_label 12`.

Radii: `radius_sm 8`, `md 12`, `lg 16`, `xl 24`, `pill/full 999`. Shapes:
extraSmall 8, small 12, medium 16, large 24, extraLarge 24, pill 50%.
Inputs 12dp radius, 1dp ink border (2dp focused). Cards/buttons 24dp. Badges and
nav highlight fully round.

**Elevation zero everywhere** — no shadows/gradients; surface contrast only
(`bg_wise_card*`, `bg_icon_circular`, etc.). Status/navigation bars `canvas_soft`,
light bar icons. Edge-to-edge via `enableEdgeToEdge` + `WindowInsets`, floating
nav offsets plus system nav inset.

### 6.4 Custom components (`ui/components/`)

`WiseCard` (white/ink/green/sage rounded card, 24dp radius, 24dp padding, no
shadow, Column scope), `StatCard`, `WisePrimaryButton`, `WiseSecondaryButton`,
`WiseTertiaryButton`, `WiseDestructiveButton` (all 48dp min, pill, 1 line
ellipsis), `WiseSwitchRow` (toggleable Role.Switch, label SectionTitle, custom
Switch colours: thumb Ink/Canvas, track Primary/Mute), `WiseDropdownField`
(label + value + rotated chevron, `DropdownMenu`), `wiseFieldColors()`
(OutlinedTextField ink/mute/negative colours, 12dp shape), `WiseBarChart`
(Canvas rounded bars width slot*0.55, optional dashed goal line `[10,8]`
1.5dp, real Text labels per slot, semantics merged content description, default
160dp height; Compose default dim alpha 0.45–0.5), `WiseLineChart` (96dp,
2dp line + 3dp dots + dashed goal, optional), `StepRing` (228dp, 10dp stroke,
`RingTrack` track, `Primary` progress, 800 ms linear-out-slow-in fill skipped at
reduce motion, start −90°, round caps, inner content, decorative semantics),
`GoalProgressBar` (8dp, pill, animated width 600 ms clamped 0..1, optional
contentDescription), `EmptyState`, `SectionHeader`, `StepHistoryRow` (60dp min,
date + source label Automatic/Adjusted/Manual + MetricLarge steps,
`steps_history_row_description` semantics), `WorkoutRow` (white 24dp card, title
type, meta line: Running → `workout_row_meta_running` (date, `mm:ss`, step count)
or `_no_steps`, manual → `workout_row_meta` date + `"%1$d min"`, notes up to 2
lines, optional delete TextButton 48dp with description). `FloatingNavBar`
(ink pill 64dp, 24dp radius, 20dp side/16dp bottom margin + nav inset, five
items icon 24 + autosize label always visible, inactive white 70%, active lime
pill with ink content sliding 220 ms, 48dp target + selected state + test tags
`nav_*`).

### 6.5 Motion

Press feedback scale 0.97 / 90 ms; ring fill/count-up 800 ms; nav highlight
220 ms; screen cross-fade 250 ms (`fade_in`/`fade_out` alpha 250 ms
decelerate_quad); Running terminal card has no smooth-scroll animation.
Reduce motion: system `ANIMATOR_DURATION_SCALE == 0` skips count-up, ring fill,
highlight slide, GoalProgressBar animation, Compose `Animatable` and hides the
Running saving spinner.

### 6.6 Other resources

* Strings: `res/values/strings.xml` (373 lines, English only) — 1 plural
  (`running_cadence_accessibility` one/other). All user-facing text resource-based
  with placeholders (e.g. `steps_history_row_description`, chart accessibility
  summaries, `goal_today_percent`, `settings_version_format`, `dashboard_steps_value_description`,
  `workout_row_meta_running`, notification strings).
* Icons (20 vectors in `res/drawable/`): `ic_add`, `ic_arrow_back`,
  `ic_calendar`, `ic_chart`, `ic_chevron_left`, `ic_chevron_right`, `ic_delete`,
  `ic_dumbbell`, `ic_edit`, `ic_home`, `ic_minus`, `ic_notification`,
  `ic_notifications`, `ic_pause`, `ic_play`, `ic_run`, `ic_settings`, `ic_timer`,
  `ic_walk`.
* Shape drawables: `bg_badge_negative/positive`, `bg_icon_circle_soft`,
  `bg_icon_circular`, `bg_segment_track`, `bg_wise_card{.dark,.green,.sage}`,
  `bg_wise_input`.
* Layout: `layout/activity_goals.xml` only (legacy Goals). All other screens are
  Compose.
* Selectors: `color/segment_bg.xml`, `color/segment_text.xml`.
* Animations: `anim/fade_in.xml`, `anim/fade_out.xml`.
* Launcher: `mipmap-*/ic_launcher.png`, `ic_launcher_round.png` (mdpi–xxxhdpi).
* Themes: `Theme.Motionfit.Base` light NoActionBar; `values-v27` adds
  light navigation bar; `values-v28` accessibilityHeading; dialog theme
  `Theme.Motionfit.Dialog`; `TextInputLayout` Wise style; segment styles.
* Fonts: 3 Inter TTFs.

### 6.7 Accessibility specifics

48dp minimum targets; content descriptions on steps/dates/timer/steps/cadence/
charts/destructive actions; ring decorative; Running announcements (started,
paused, resumed, interrupted, saved) via `announceForAccessibility` and plurals
for cadence; em dash + “unavailable” when no valid value; steps detail start/end
padding for RTL symmetry; forms `adjustResize`; `liveRegion Polite` on
Settings tracking status; chart accessibility summary strings
(`chart_steps_accessibility_summary` etc.); Goals inputs `labelFor`.
Automated checks: contrast tokens, 360dp/1.3× layouts, nav label autosizing,
chart summaries, 48dp actions. TalkBack/reduced-motion/RTL/physical audits
`NOT RUN` (see `docs/testing.md`).

---

## 7. Build, CI, benchmark

### 7.1 Versions and config

Gradle wrapper 9.6.0, AGP 9.4.0 (built-in Kotlin 2.2.10), `compileSdk 37`,
`minSdk 26`, `targetSdk 36`, Java 17 compile options, applicationId
`io.github.praneetx.motionfit`, `versionCode 2`, `versionName "2.0.0"`.
`settings.gradle.kts` includes `:app`, `:benchmark`; repositories google +
mavenCentral. `gradle.properties`: JVM `-Xmx3072m`, AndroidX, non-transitive R,
parallel, caching, `android.disallowKotlinSourceSets=false`,
`org.gradle.tooling.parallel=true`.

Key libraries (`gradle/libs.versions.toml`): Compose BOM 2026.09.00 (material3
1.5.0, foundation 1.13.0), Navigation Compose 2.10.2, Room 2.8.5, Hilt 2.59.2,
KSP 2.2.10-2.0.2, coroutines 1.11.0, lifecycle 2.10.0, serialization 1.9.0,
benchmark-macro-junit4 1.4.1, uiautomator 2.3.0, Robolectric 4.16, JUnit 4.13.2,
Turbine 1.2.1, androidx.test core 1.7.0 / junit 1.3.0 / runner 1.7.0 /
espresso 3.7.0 / core-testing 2.2.0. `datastore-preferences 1.3.0` is declared
but not used by app code. Release build: R8 minify + resource shrink,
`proguard-rules.pro` comment-only (no custom keep rules; relies on consumer
rules). Custom `benchmark` build type initialised from release with debug
signing; no production keystore/signing config (`docs/setup.md` says release
signing not configured). `buildConfig = true` for `BuildConfig.VERSION_NAME`.
No unit tests for FormatUtils; all JVM tests run with Robolectric-enabled
resources (`unitTests.isIncludeAndroidResources = true`).

### 7.2 CI (`.github/workflows/android-ci.yml`)

Trigger push + pull_request; `ubuntu-latest`, timeout 40m, concurrency cancel in
progress; Temurin Java 21; `gradle/actions/setup-gradle@v4`; steps
`:app:assembleDebug`, `:app:testDebugUnitTest`, `:app:lintDebug`,
`:app:assembleDebugAndroidTest :benchmark:assembleBenchmark`; upload `gradle-reports`
on failure. No emulator — instrumented and macrobenchmark only compile-checked.

### 7.3 Benchmark (`benchmark/`)

`com.android.test` module, namespace `io.github.praneetx.motionfit.macrobenchmark`,
`minSdk 28`, `targetSdk 36`, target `:app`, self-instrumenting,
`StartupBenchmark.coldStartupToFirstFrame`: `MacrobenchmarkRule.measureRepeated(
packageName, StartupTimingMetric, iterations = 5, StartupMode.COLD, setupBlock =
{ startActivityAndWait(); click text "Skip for now" if present within 3 s;
waitForIdle(); pressHome() }) { startActivityAndWait(); waitForIdle() }`.
Only cold startup is measured; scroll jank stays manual because seeded workout
data isn't creatable from instrumentation. `docs/testing.md` current status:
instrumented tests, macrobenchmark, baseline profile **NOT RUN** on this machine
(no emulator/device). Last recorded historical V2 run (2026-10-27, API 30
emulator, 1080×1920 480 dpi / 360×640dp, no step sensor): 104 instrumented
tests passed; those test files now differ after the Compose migration.

### 7.4 Documentation staleness found

* `docs/architecture.md` still describes layers/components using old Java names
  and says the service layer is Java; actual service and repositories are Kotlin.
* `docs/v2-spec.md` records the V2 plan state (database version 2, targetSdk 34,
  View/XML screens); actual app is Compose + Room v3 + targetSdk 36.
* `CONTRIBUTING.md` says services/receivers and legacy Goals remain Java; actual
  services/receivers are Kotlin (only Goals/BaseActivity/EdgeToEdge/legacy
  helper/helper tests remain Java).
* `docs/testing.md` historical table names/counts (104 tests, old class names)
  do not match current Compose-migration test files (102 JVM tests pass;
  instrumented suite not rerun here).
* `docs/ui-design.md` mentions “Goal steppers are view-only UI logic”; actual
  steppers update text inputs and validation runs on Save.

---

## 8. Parity checklist

Status legend: `COVERED (native)` = exists in native app now; `TODO` = Flutter
work not started. Migration status for everything is **TODO** (Phase 0 only).

| Feature | Native location | Flutter plan | Status |
|---|---|---|---|
| Today dashboard (date nav, steps ring hero, log steps, workout summary, recent, empty/error/loading) | `ui/screens/today/TodayScreen.kt`, `DashboardViewModel`, `DashboardRepository` | `lib/features/today/{data,domain,presentation}` with Riverpod notifier + freezed state; `DashboardRepository` drift-backed; same states/copy/test keys | TODO |
| Run screen (Ready/Running/Paused/Finishing/Summary/Recovery/Error, timer, steps, cadence, permission/status card, keep-screen-on, announcements) | `ui/screens/running/RunningScreen.kt`, `RunningViewModel` | `lib/features/run/*`; one notifier per screen; platform channel for RunController (start/pause/resume/finish/discard/snapshot listener); method/event channel or Pigeon | TODO |
| Workouts list (filter, rows, exact running metadata, empty/error/loading, delete confirm) | `ui/screens/workouts/WorkoutsScreen.kt`, `WorkoutsViewModel`, `WorkoutRepository` | `lib/features/workouts/*`; drift DAO watch streams | TODO |
| New/Edit workout (type, date picker, duration, notes, single Save pill, delete, read-only recorded run metrics, exact-seconds preservation rule) | `ui/screens/workouts/WorkoutEditScreen.kt`, `WorkoutEditViewModel` | `lib/features/workouts/presentation/workout_edit/*`; same validation + preservation rule | TODO |
| Progress (Day/Week/Month, range nav, steps hero + bar chart, minutes/workouts charts, best/active days, 7-day history, empty/error) | `ui/screens/progress/ProgressScreen.kt`, `SummaryViewModel`, `SummaryRepository` | `lib/features/progress/*`; custom `WiseBarChart`/`WiseLineChart` painters + semantics + golden tests | TODO |
| Steps detail (date, autosize total, calibration dialog with auto-aware helper, tracking status card, full history, no nav) | `ui/screens/steps/StepsScreen.kt`, `StepsViewModel` | `lib/features/steps/*` | TODO |
| Settings (Goals link, auto-tracking card + truthful statuses + permission/battery actions, reminders + time picker + test notification, clear data confirm, version, privacy footer) | `ui/screens/settings/SettingsScreen.kt`, `SettingsViewModel` | `lib/features/settings/*`; platform channel for settings deep links + permissions | TODO |
| Onboarding (welcome/privacy, goals, auto opt-in, permission note, Skip keeps values, Finish validates/saves) | `ui/screens/onboarding/OnboardingScreen.kt`, `OnboardingViewModel` | `lib/features/onboarding/*` | TODO |
| Goals editor (Java/XML; steppers ±500/±5, validation, today progress %, save finish/Toast) | `activities/GoalsActivity.java`, `GoalsViewModel.java`, `activity_goals.xml` | `lib/features/goals/*`; Flutter widgets replacing XML, same rules/limits/copy | TODO |
| Floating nav (5 tabs, ink pill, lime highlight slide, autosize labels, insets) | `ui/components/FloatingNavBar.kt`, `ui/navigation/Routes.kt` | `lib/core/widgets/floating_nav_bar.dart` + `go_router` StatefulShellRoute | TODO |
| UI design system (colour/type/spacing/radii tokens, WiseCard, buttons, switch row, dropdown, fields, ring, progress bar, charts, rows, empty/section header) | `ui/theme/*`, `ui/components/*`, `res/values/*` | `lib/core/theme/*` `ThemeExtension`s + `lib/core/widgets/*`; widgetbook/gallery + goldens | TODO |
| Motion & reduced motion | `UiAnimations.java`, components | `lib/core/utils/motion.dart`; check `MediaQuery.disableAnimations`/platform scale | TODO |
| Room DB v3 schema (`fitness_tracker.db`, 5 tables, indices, room_master_table, user_version, defaults) | `database/*`, `schemas/.../3.json` | drift database with identical table/column names in `lib/core/db`; open existing file; decide v3 vs v4 + drop `room_master_table` (ASK) | TODO |
| Migrations v2→v3 (and v1→v2 fixture) | `MotionfitDatabase.kt`, `FitnessDatabaseHelper.kt` | drift schema v3/v4 + migration tests + real Room v3 fixture asset | TODO |
| Step-count engine (checkpoint/delta, calibration, day rollover, reboot/raw decrease, source values, retry on conflict) | `logic/StepCountEngine.kt`, `StepsRepository.kt` | `lib/features/steps/domain/step_count_engine.dart` + drift repository with atomic updates; port all 21 tests | TODO |
| Cadence tracker (30 s window, ≥5 s, ≥2 samples, reset, decay) | `logic/CadenceTracker.kt` | Dart port + unit tests | TODO |
| Running clock/controller (monotonic timer, pause/resume, boot recovery, command validation, snapshots) | `logic/RunningSessionClock.kt`, `RunningSessionController.kt` | Dart port + `RunController` backed by platform elapsedRealtime | TODO |
| Tracking mode resolver + truthful status | `logic/TrackingModeResolver.kt`, `ActivityTrackingService.getEffectiveStatus` | Dart port + platform adapter | TODO |
| Activity summary & goal progress calculations | `logic/ActivitySummaryCalculator.kt`, `GoalProgressCalculator.kt` | Dart ports + tests | TODO |
| Duration rounding, date utils, formatting, validation | `logic/WorkoutDuration.kt`, `utils/DateUtils`, `FormatUtils`, `ValidationUtils`, `LoadResult`, `OperationResult` | Dart ports + tests incl. FormatUtils tests (fills existing gap) | TODO |
| Repositories + data reset + settings + goals + workouts + running session transaction | `repositories/*` | drift DAOs per feature + `lib/features/*/data`; port error strings and retry/best-effort semantics | TODO |
| Android tracking service (FGS health, sensor listener, boot/reminder receivers, notifications, channels 1001/1002, actions/extras, SharedPreferences `tracking_status`, broadcasts) | `services/*`, `AndroidManifest.xml`, `MotionfitApplication.java` | Keep Kotlin service/receivers in Flutter Android module; MethodChannel/EventChannel/Pigeon bridge; preserve channel IDs, FGS type, notification actions, boot behavior, app foreground/background hooks | TODO |
| iOS tracking (CMPedometer, background timer/session, local notifications, permission flows) | — (no iOS native today) | Swift `CMPedometer` + `UserNotifications` + EventChannel; document iOS background limits; Info.plist `NSMotionUsageDescription` | TODO |
| Benchmarks & performance | `benchmark/StartupBenchmark.kt` | Flutter performance integration tests/DevTools; margin proposed below | TODO |
| Tests (JVM + instrumented + accessibility) | `app/src/test`, `app/src/androidTest` | `flutter_test`, `mocktail`, drift in-memory + schema verification, golden tests, `integration_test` | TODO |
| CI | `.github/workflows/android-ci.yml` | Linux analyze/test/Android build + macOS iOS build; release workflow in Phase 7 | TODO |
| Privacy/offline guarantees | manifest, `PRIVACY.md` | release manifest no INTERNET + CI verification; no analytics/crash/ads; update privacy/limitations docs | TODO |

Deliberately out of scope (do not add): GPS/location, distance, pace, routes,
calories, heart rate, sleep, accounts, sync, export/import (unless separately
approved), dark mode, dynamic colour, Wear OS/widgets.

---

## 9. Proposed performance margin (vs native)

Native baseline numbers are **not currently measured** (`StartupBenchmark` is
compiled only / NOT RUN, and no device is attached). Proposal to be applied in
Phase 6 once both apps are measured on the same device/emulator under the same
conditions (cold start, release/profile builds, 5 iterations, same seeded data):

* **Cold start to first frame:** Flutter ≤ native + **150 ms** and within
  **+15%** of native median (target “no perceptible regression”).
* **Key-screen transition (Today→Workouts, Today→Run, tab switches):**
  ≤ native + **50 ms** / **+10%** median.
* **Scroll / list rendering:** missed-frame rate and p90 frame build/raster
  within **+10%** of native, no sustained jank on 360dp/60 Hz emulator.
* **Interaction response (button press → visible state change):** ≤ **100 ms**
  or native + 16 ms, whichever is larger.
* **Memory:** steady-state RSS at Today/Progress within **+30%** of native,
  no growth over repeated navigation.
* **Startup work:** no deferred DB opening on first frame beyond the native
  equivalent; measure with a pre-populated profile (e.g., 365 days of steps +
  workouts) in addition to an empty profile.

Any metric exceeding these margins blocks Phase 7 sign-off until explained or
fixed. Native numbers must be recorded first in Phase 6 (or Phase 1 baseline)
on the same hardware.

---

## 10. Open questions

1. **Application ID (Phase 1 confirmation):** keep `io.github.praneetx.motionfit`
   for the Flutter Android app and `bundle id` equivalent
   (`io.github.praneetx.motionfit`) for iOS? Safest assumption: keep the same
   Android application ID for in-place upgrade; iOS bundle id is new. Confirm.
2. **Flutter project location in the repo:** native code stays for now. Proposal:
   place the Flutter app in a new `flutter/` directory (or `mobile/`), keep the
   current `app/` + `benchmark/` untouched until Phase 7. Which do you prefer?
3. **Database schema version in Phase 2:** drift can open the existing Room v3
   file (`user_version=3`) if it accepts the Room schema and ignores
   `room_master_table`; alternatively bump to `schemaVersion 4` with a migration
   that drops `room_master_table` and sets `user_version=4`. Both must preserve
   all rows and be tested against a real Room v3 fixture. **Per the ground rule
   “altering DB schema version — stop and ask”, this choice will be asked again
   before implementation; note your preference now if you have one.**
4. **`tracking_status` SharedPreferences:** preserve the stored
   `start_result` value (best-effort) or treat it as transient and recompute on
   launch? Safest: read it once if present, otherwise start from
   `NOT_ATTEMPTED`.
5. **iOS background tracking scope:** iOS has no direct equivalent of an
   always-on step sensor foreground service. Plan: use `CMPedometer` historical
   queries and live updates while the app/session is active, plus local
   notifications for the timer; document background limits like Android’s
   app-open-only mode. Confirm this is acceptable or specify a desired
   background mode.
6. **HealthKit / Health Connect:** task says “optional opt-in … requesting only
   used types.” No existing native integration. Safest assumption: **do not add
   health platform integration** in the migration (it is not in the current app
   and would add permissions/types); add only if explicitly approved, and then
   read-only first. Confirm.
7. **iOS permission strings / extra Info.plist keys:** assume
   `NSMotionUsageDescription` and notification usage text; no location keys
   because no GPS. OK?
8. **Exact Android intent extras/deep links** (`OPEN_RUN`, `CONFIRM_STOP`,
   `OPEN_WORKOUTS`, `OPEN_PROGRESS`, `OPEN_WORKOUT`): keep identical extra names
   for notification actions/compatibility? Safest: yes.
9. **Notification channel IDs and notification IDs** (`1001`, `1002`, channel
   names `activity_reminders`, `automatic_step_tracking`, action names): keep
   identical for Android upgrade continuity. Confirm.
10. **Deep-link/settings shortcuts on iOS:** the “Battery settings” and
    “App notification settings” intents have no iOS equivalent; plan to hide or
    adapt them on iOS (only local notification permission + app settings link if
    available). Acceptable?
11. **“Clear all local data”** resets onboarding and settings to defaults;
    confirm Flutter should preserve exact same semantics (including deleting an
    in-progress run and resetting `onboarding_completed=false`, so onboarding
    shows again) — yes by default.
12. **Documentation leftovers:** stale statements in `docs/v2-spec.md`,
    `docs/architecture.md`, `CONTRIBUTING.md`, `docs/ui-design.md` — update in
    Phase 7 alongside README/architecture/CHANGELOG, or leave docs untouched
    during migration? Safest: add migration docs under `docs/migration/` and
    update existing docs in Phase 7.
13. **Performance device target:** which Android/iOS device or emulator should
    be the reference for the margins in §9 (API level, resolution, macOS CI
    cannot run iOS simulator device benchmarks easily)? Safest: Android emulator
    API 36 / 1080×2400 60 Hz and a physical mid-range device for manual checks.
14. **iOS deployment target:** propose iOS 15+ (Swift concurrency/CMPedometer
    availability) unless you need older. Confirm or specify minimum.
15. **Branch workflow:** Phase commits stay local on `flutter-migration`; do not
    push to remote until you ask (per standing rule). Confirm.

---

**Stopping here for review before Phase 1.** No source files were modified; only
this inventory document was added.
