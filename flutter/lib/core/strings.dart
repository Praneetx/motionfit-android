/// User-facing strings shared by every screen.
///
/// Values are copied verbatim from the native `strings.xml` so both apps stay
/// wording-identical.
class AppStrings {
  const AppStrings._();

  // App
  static const String appName = 'Motionfit';
  static const String appVersion = '2.1.0';

  // Navigation
  static const String navToday = 'Today';
  static const String navRun = 'Run';
  static const String navWorkouts = 'Workouts';
  static const String navProgress = 'Progress';
  static const String navSettings = 'Settings';

  // Titles
  static const String titleSteps = 'Daily Steps';
  static const String titleWorkouts = 'Workouts';
  static const String titleAddWorkout = 'Add Workout';
  static const String titleEditWorkout = 'Edit Workout';
  static const String titleGoals = 'Fitness Goals';
  static const String titleProgress = 'Progress';
  static const String titleSettings = 'Settings';
  static const String titleToday = 'Today';
  static const String titleYesterday = 'Yesterday';
  static const String titleRun = 'Run';

  // Actions
  static const String actionBack = 'Back';
  static const String actionDelete = 'Delete';
  static const String actionSave = 'Save';
  static const String actionCancel = 'Cancel';
  static const String actionRetry = 'Retry';
  static const String actionOk = 'OK';
  static const String actionAdd = 'Add';
  static const String actionLogSteps = 'Log steps';
  static const String actionAddWorkout = 'Add workout';
  static const String actionSaveGoals = 'Save goals';
  static const String genericError = 'Something went wrong. Please try again.';

  // Onboarding
  static const String onboardingWelcomeTitle = 'Welcome to Motionfit';
  static const String onboardingWelcomeBody =
      'A short setup, then everything stays on this device. You can skip any part of it.';
  static const String onboardingPrivacyTitle = 'Private by design';
  static const String onboardingPrivacyBody =
      'Motionfit works fully offline. There is no account, no analytics and no internet permission. Your steps, workouts and goals stay on your device.';
  static const String onboardingGoalsTitle = 'Your daily goals';
  static const String onboardingGoalsBody =
      'These are your current goals. Skipping keeps them exactly as they are; finishing saves the values shown below. Past records are never changed.';
  static const String onboardingAutoTitle = 'Automatic counting';
  static const String onboardingAutoBody =
      'Optional. Motionfit can count steps with the device step counter and show a persistent notification while it tracks. Counting starts from the moment you turn it on, so use a manual total if you want to include earlier steps.';
  static const String onboardingAutoPermissionNote =
      'If you turn this on and finish, Android may ask for activity and notification access. Denying keeps manual entry and workouts available. No location is ever requested.';
  static const String onboardingFinish = 'Save goals and continue';
  static const String onboardingSkip = 'Skip for now';

  // Today
  static String dashboardGoalOfSteps(String goal) => 'of $goal steps';
  static const String dashboardRecentTitle = 'Recent';
  static const String dashboardEmptyRecent = 'No workouts recorded yet.';
  static const String dashboardEmptyTitle = 'No activity yet';
  static const String dashboardErrorTitle = 'Could not load this day';
  static const String dashboardError =
      'Could not load your activity data. Please try again.';
  static const String dashboardNoStepsYet = 'Log today’s count to get started.';
  static const String contentDescPreviousDay = 'Previous day';
  static const String contentDescNextDay = 'Next day';
  static const String dashboardEditSteps = 'Log steps';

  static String dashboardEditStepsOnDate(String date) => 'Edit steps for $date';

  static String dashboardDateDescription(String date) => 'Selected date: $date';

  static String dashboardStepsValueDescription(
    String steps,
    String percent,
    String goal,
  ) => '$steps steps, $percent of $goal goal';

  static const String labelWorkoutTime = 'Workout time';
  static const String labelWorkoutsCount = 'Workouts';
  static const String labelMin = 'min';
  static const String goalMet = 'Goal met';

  static String workoutTimeRatio(String minutes, String goal) =>
      '$minutes / $goal min';

  // Steps
  static const String stepsSourceManual = 'Manual';
  static const String stepsSourceSensor = 'Automatic';
  static const String stepsSourceAdjusted = 'Adjusted';
  static const String stepsHistoryTitle = 'Step history';
  static const String stepsHistoryEmpty =
      'No step records yet.\nTap “Log steps” to add a total.';

  static String stepsHistoryRowDescription(
    String date,
    String source,
    String steps,
  ) => '$date, $source, $steps steps';

  static const String stepsDialogTitle = 'Log steps';
  static const String stepsFieldLabel = 'Step total';
  static const String stepsHint = 'e.g. 6500';
  static const String stepsGoHint =
      'Tap a day in the history to edit its total.';
  static const String stepsErrorEmpty = 'Please enter a step count.';
  static const String stepsErrorNotNumber = 'Please enter digits only.';
  static const String stepsErrorNegative = 'Steps cannot be negative.';
  static const String stepsErrorTooLarge = 'That number is too large.';
  static const String stepsSaved = 'Step total saved.';
  static const String stepsSaveFailed =
      'Could not save the step total. Please try again.';
  static const String stepsTrackingTitle = 'Automatic counting';
  static const String stepsTrackingManage = 'Manage automatic counting';
  static const String stepsTrackingOffDetail =
      'Manual entry only. Turn on automatic counting in Settings to use the device step counter.';
  static const String stepsTrackingActiveDetail =
      'Counting automatically. A persistent notification is shown while tracking.';
  static const String stepsTrackingAppOpenNotifications =
      'Notifications are blocked, so steps count only while Motionfit is open.';
  static const String stepsTrackingAppOpenFallback =
      'Android did not allow background tracking, so steps count only while Motionfit is open.';
  static const String stepsTrackingUnavailableSensor =
      'No step counter was found on this device. Manual entry still works.';
  static const String stepsTrackingUnavailablePermission =
      'Activity access is denied. Manual entry and workouts still work.';

  static String stepsSelectedValueDescription(String steps, String date) =>
      '$steps steps on $date';

  static String stepsDialogHelperManual() =>
      'This becomes the total for this day. Automatic counting is off, so the sensor is not used.';
  static String stepsDialogHelperAuto() =>
      'This becomes the total for this day. Future automatic steps continue from here.';

  // Tracking status
  static const String trackingStatusOff = 'Off';
  static const String trackingStatusActive = 'Active';
  static const String trackingStatusAppOpenOnly = 'App-open only';
  static const String trackingStatusUnavailable = 'Unavailable';

  static String trackingStatusDescription(String label) =>
      'Automatic counting status: $label';

  // Workouts
  static const String workoutsEmpty = 'No workouts yet.';
  static const String workoutsErrorTitle = 'Could not load workouts';
  static const String workoutsError =
      'Could not load your workout history. Please try again.';
  static const String workoutsFilterAll = 'All types';

  static String workoutDurationValue(int minutes) => '$minutes min';

  static String workoutRowMeta(String date, String duration) =>
      '$date, $duration';

  static String workoutRowMetaRunning(
    String date,
    String clock,
    String steps,
  ) => '$date, $clock, $steps steps';

  static String workoutRowMetaRunningNoSteps(String date, String clock) =>
      '$date, $clock, steps unavailable';

  static const String workoutRowMetaRunningNoStepsSuffix = 'steps unavailable';
  static const String workoutRunningMetricsTitle = 'Recorded run';
  static const String workoutRunningMetricsCaption =
      'Exact values saved by Running mode. Steps are read-only.';
  static const String workoutRecordedDurationLabel = 'Recorded duration';
  static const String workoutRecordedStepsLabel = 'Steps';
  static const String workoutRecordedStepsUnavailable = 'Unavailable';

  static String workoutDeleteActionDescription(String type, String date) =>
      'Delete $type workout from $date';

  static String workoutEditActionDescription(String type, String date) =>
      'Edit $type workout from $date';

  static String workoutNotesLabel(String notes) => 'Notes: $notes';

  static const String workoutDeleteTitle = 'Delete workout?';
  static const String workoutDeleteMessage =
      'This workout will be permanently removed. This cannot be undone.';
  static const String workoutDeleteFailed = 'Could not delete the workout.';
  static const String workoutMissing = 'This workout could not be found.';

  // Workout editor
  static const String workoutTypeLabel = 'Workout type';
  static const String workoutDurationLabel = 'Duration (minutes)';
  static const String workoutDurationHint = 'e.g. 30';
  static const String labelDate = 'Date';
  static const String workoutNotesField = 'Notes (optional)';
  static const String workoutNotesHint = 'Optional notes';
  static const String workoutBtnSave = 'Save workout';
  static const String workoutDurationRequired =
      'Duration must be a whole number greater than zero.';
  static const String workoutDateInvalid = 'Please choose a valid date.';
  static const String workoutNotesTooLong =
      'Notes are too long (maximum 500 characters).';
  static const String workoutSaved = 'Workout saved.';
  static const String workoutUpdated = 'Workout updated.';
  static const String workoutDeleted = 'Workout deleted.';
  static const String workoutDeleteWorkout = 'Delete workout';

  static String workoutAdded(String timestamp) => 'Added $timestamp';
  static String workoutUpdatedAt(String timestamp) => 'Updated $timestamp';

  // Goals
  static const String goalsStepLabel = 'Daily step goal';
  static const String goalsMinutesLabel = 'Daily workout minutes goal';
  static const String goalsDecreaseSteps = 'Decrease daily step goal';
  static const String goalsIncreaseSteps = 'Increase daily step goal';
  static const String goalsDecreaseMinutes =
      'Decrease daily workout minutes goal';
  static const String goalsIncreaseMinutes =
      'Increase daily workout minutes goal';
  static const String goalsSaveFailed = 'Could not save the goals.';
  static const String goalsInvalid =
      'Goals must be whole numbers greater than zero.';
  static const String goalsCaption =
      'Changes apply from now on. Past days keep their records.';

  static String goalTodayPercent(String percent) => 'Today: $percent';

  // Progress
  static const String progressTabDaily = 'Day';
  static const String progressTabWeekly = 'Week';
  static const String progressTabMonthly = 'Month';
  static const String progressBestDay = 'Best step day';
  static const String progressActiveDays = 'Active days';
  static const String progressEmptyTitle = 'No activity for this period';
  static const String progressEmpty = 'Log steps or shift the period.';
  static const String progressErrorTitle = 'Could not load progress';
  static const String progressError =
      'Could not load your progress data. Please try again.';

  static String progressPeriodDescription(String label) => 'Showing $label';

  static const String chartStepsAccessibilitySummaryEmptyPrefix =
      'Steps chart. No steps recorded for ';

  static String chartStepsAccessibilitySummaryEmpty(String period) =>
      'Steps chart. No steps recorded for $period.';

  static String chartStepsAccessibilitySummary(
    String steps,
    String average,
    String bestDate,
    String bestSteps,
    String period,
  ) =>
      'Steps chart. $steps steps this period, average $average per day. '
      'Best day $bestDate with $bestSteps steps. $period';

  static String chartMinutesAccessibilitySummary(
    String minutes,
    String period,
  ) => 'Workout time chart. $minutes minutes this period. $period';

  static String chartWorkoutsAccessibilitySummary(
    String workouts,
    String activeDays,
    String period,
  ) =>
      'Workout count chart. $workouts workouts on $activeDays active days. $period';

  static const String progressPrev = 'Previous period';
  static const String progressNext = 'Next period';
  static const String progressStepsThisPeriod = 'Steps this period';
  static const String progressAverage = 'Average per day';
  static String progressGoalLegend(String goal) => 'Goal $goal';
  static const String progressStepHistoryTitle = 'Step history';
  static const String progressStepHistoryEmpty =
      'Log today’s steps to start your history.';
  static const String progressStepHistoryAction = 'View all';
  static const String chartMinutesTitle = 'Workout time';
  static const String chartWorkoutsTitle = 'Workout count';

  static String chartAccessibilitySummary(int bars, int highest) =>
      'Chart with $bars bars. Highest value $highest.';

  // Settings
  static const String settingsGoalsSection = 'Fitness goals';
  static const String settingsRemindersSection = 'Reminders';
  static const String settingsDataSection = 'Local data';
  static const String settingsAboutSection = 'About';
  static const String settingsAutoSection = 'Automatic step counting';
  static const String settingsAutoOffDetail =
      'Count steps automatically using the device’s step counter. Manual entry always works.';
  static const String settingsAutoActiveDetail =
      'Counting in the background. A persistent notification is shown while tracking.';
  static const String settingsAutoAppOpenNotifications =
      'Notifications are blocked, so Android does not allow always-on counting. Steps count while Motionfit is open.';
  static const String settingsAutoAppOpenFallback =
      'Android did not allow the background service. Steps count while Motionfit is open.';
  static const String settingsAutoAppOpenStarting =
      'Steps count while Motionfit is open. Background counting starts when Android allows it.';
  static const String settingsAutoUnavailableSensor =
      'This device has no step counter. Manual entry and workouts still work.';
  static const String settingsAutoUnavailableActivity =
      'Activity access is denied. Automatic counting stays unavailable; manual entry still works.';
  static const String settingsAutoUnavailableService =
      'Automatic counting is unavailable right now. Manual entry still works.';
  static const String settingsAutoAllowActivity = 'Allow activity access';
  static const String settingsAutoAllowNotifications = 'Allow notifications';
  static const String settingsAutoBatterySettings = 'Battery settings';
  static const String settingsAutoLimits =
      'Background tracking depends on Android and the device maker’s battery settings. A force-stopped app cannot be restarted by Motionfit.';
  static const String settingsAutoEnabled = 'Automatic counting turned on.';
  static const String settingsAutoDisabled = 'Automatic counting turned off.';
  static const String settingsAutoSaveFailed =
      'Could not save the automatic counting setting.';
  static const String onboardingSaveFailed =
      'Could not save onboarding. Please try again.';
  static const String settingsAutoPermissionDenied =
      'Permission denied. Automatic counting stays limited; manual entry still works.';
  static const String settingsAutoSettingsUnavailable =
      'Android settings are not available on this device.';
  static const String settingsReminderTime = 'Reminder time';
  static const String settingsChangeTime = 'Change time';
  static const String settingsReminderSaved = 'Reminder settings saved.';
  static const String settingsReminderSaveFailed =
      'Could not save reminder settings.';
  static const String settingsNotificationsBlocked =
      'Notifications are blocked. Allow them in system settings to receive reminders.';
  static const String settingsTestNotification = 'Send test notification';
  static const String notificationTestTitle = 'Test reminder';
  static const String settingsReminderTestHint =
      'Reminders are scheduled locally. Android may delay them to save battery, and they stop if the app is force-stopped.';
  static const String settingsClearData = 'Clear all local data';
  static const String settingsClearTitle = 'Clear all data?';
  static const String settingsClearMessage =
      'This permanently deletes every step record and workout and discards any run in progress. It resets goals, reminders and automatic counting. This cannot be undone.';
  static const String settingsClearConfirm = 'Delete everything';
  static const String settingsCleared = 'All local data cleared.';
  static const String settingsClearFailed = 'Could not clear the data.';
  static const String settingsGoGoals = 'Edit fitness goals';
  static const String settingsGoProgress = 'View progress summaries';
  static const String settingsStays = 'Everything stays on this device.';
  static const String settingsPermissionCaption =
      'Android 13 and newer ask for notification permission. If you deny it, reminders stay off and everything else keeps working.';
  static const String settingsClearSubtitle =
      'Deletes every step and workout, then resets goals and reminders.';

  static String settingsVersionFormat(String version) => 'Version $version';

  // Running
  static const String runningClose = 'Close run screen';
  static const String runningSubtitle =
      'Timer and steps only. No GPS, distance or pace.';
  static const String runningDash = '-';
  static const String runningTimerLabel = 'Elapsed time';
  static const String runningStepsLabel = 'Steps';
  static const String runningCadenceLabel = 'Cadence';
  static const String runningStepsHelper = 'From the device step counter';
  static const String runningCadenceHelper = 'Rolling 30-second estimate';
  static const String runningStateReady = 'Ready';
  static const String runningStateRunning = 'Running';
  static const String runningStatePaused = 'Paused';
  static const String runningStateInterrupted = 'Interrupted';
  static const String runningStateSaved = 'Saved';
  static const String runningStateSaving = 'Saving';
  static const String runningStateError = 'Unavailable';
  static const String runningStart = 'Start run';
  static const String runningPause = 'Pause';
  static const String runningResume = 'Resume';
  static const String runningStop = 'Stop';
  static const String runningBackNote =
      'Leaving this screen does not stop the run. Open Run again to return.';

  static String runningTimerAccessibility(String clock) =>
      'Elapsed time $clock';

  static String runningStepsAccessibility(String steps) => 'Steps $steps';

  static const String runningStepsUnavailableAccessibility =
      'Steps unavailable';
  static const String runningCadenceUnavailableAccessibility =
      'Cadence unavailable';

  static String runningCadenceAccessibility(int cadence) => cadence == 1
      ? 'Cadence 1 step per minute'
      : 'Cadence $cadence steps per minute';

  static const String runningStatusReadyTitle = 'Timer and steps ready';
  static const String runningStatusReadyBody =
      'Activity access and notifications are available. A run may show a persistent notification while it is active.';
  static const String runningStatusTimerOnlyTitle = 'Timer-only run';
  static const String runningStatusActivityBody =
      'Activity access is off. Steps, cadence and background timing are unavailable. The timer still works while this screen is open.';
  static const String runningStatusNoSensorBody =
      'This device does not report a step counter. Steps and cadence stay unavailable; the timer still works.';
  static const String runningStatusNotificationsTitle =
      'Background timing may stop';
  static const String runningStatusNotificationsBody =
      'Notifications are off. Motionfit will not run a hidden tracker, so live updates may stop when you leave this screen or lock the device. The timer is saved when you return.';
  static const String runningStatusBackgroundOnTitle =
      'Background timing is on';
  static const String runningStatusBackgroundOnBody =
      'A visible notification stays while this run is active. The timer and steps are saved on this device.';
  static const String runningStatusBackgroundOffTitle =
      'Background timing is unavailable';
  static const String runningStatusBackgroundOffBody =
      'Android did not keep the tracking service running. The timer is saved, but live updates may stop when you leave this screen.';
  static const String runningGrantActivity = 'Allow activity access';
  static const String runningOpenNotificationSettings = 'Notification settings';
  static const String runningRecoveryTitle = 'This run was interrupted';
  static const String runningRecoveryBody =
      'Motionfit could not keep the timer running, for example after a restart. Downtime is not counted. Resume from the last recorded value, finish and save it, or discard it.';
  static const String runningRecoveryFinish = 'Finish and save';
  static const String runningRecoveryDiscard = 'Discard';
  static const String runningStopConfirmTitle = 'Stop and save this run?';
  static const String runningStopStepsUnknown = 'steps unavailable';
  static const String runningConfirmButton = 'Stop and save';
  static const String runningKeepRunning = 'Keep running';
  static const String runningDiscardTitle = 'Discard this run?';
  static const String runningDiscardMessage =
      'No workout will be saved. This cannot be undone.';
  static const String runningDiscardConfirm = 'Discard run';
  static const String runningSavedTitle = 'Saved to Workouts';
  static const String runningSavedBody =
      'Your run is saved on this device. The in-progress session has been removed, so stopping again cannot create a second record.';
  static const String runningDone = 'Done';
  static const String runningSaving = 'Saving your run…';
  static const String runningSaveFailedTitle = 'The run was not saved';
  static const String runningSaveFailedBody =
      'The session is still safe on this device. Check the details and try again.';
  static const String runningErrorTitle = 'Running is not available';
  static const String runningErrorBody =
      'The tracking service could not be opened. Try again.';
  static const String runningRetry = 'Try again';
  static const String runningActionFailed =
      'The run could not be updated. Try again.';
  static const String runningCouldNotStart =
      'The run could not be started. Try again.';
  static const String runningCouldNotSave =
      'The run could not be saved. The session is still safe; try again.';
  static const String runningCouldNotDiscard =
      'The run could not be discarded. Try again.';
  static const String runningAnnounceStarted = 'Run started. Timer running.';
  static const String runningAnnounceResumed = 'Run resumed.';
  static const String runningAnnouncePaused = 'Run paused.';
  static const String runningAnnounceInterrupted =
      'Run interrupted. Recovery choices are available.';
  static const String runningAnnounceSaved = 'Run saved to Workouts.';
  static const String runningAnnounceDiscarded =
      'Run discarded. No workout was saved.';

  static String runningStopConfirmMessage(String clock, String steps) =>
      'Save $clock and $steps to Workouts? This run cannot be resumed.';

  static String runningStopSteps(String steps) => '$steps steps';

  static String runningSavedDetails(String clock, String steps) =>
      'Duration $clock | $steps';
}
