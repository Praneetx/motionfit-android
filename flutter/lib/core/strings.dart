/// User-facing strings shared by the design-system widgets.
///
/// Values are copied verbatim from the native `strings.xml` so both apps stay
/// wording-identical. Feature screens extend this file in Phase 4.
class AppStrings {
  const AppStrings._();

  // App
  static const String appName = 'Motionfit';

  // Navigation
  static const String navToday = 'Today';
  static const String navRun = 'Run';
  static const String navWorkouts = 'Workouts';
  static const String navProgress = 'Progress';
  static const String navSettings = 'Settings';

  // Actions
  static const String actionBack = 'Back';
  static const String actionDelete = 'Delete';
  static const String actionSave = 'Save';
  static const String actionCancel = 'Cancel';
  static const String actionRetry = 'Retry';
  static const String actionOk = 'OK';
  static const String actionAdd = 'Add';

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

  // Workouts
  static const String workoutRowMetaRunningNoStepsSuffix = 'steps unavailable';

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

  static String workoutDeleteActionDescription(String type, String date) =>
      'Delete $type workout from $date';

  // Charts / progress
  static String chartAccessibilitySummary(int bars, int highest) =>
      'Chart with $bars bars. Highest value $highest.';
}
