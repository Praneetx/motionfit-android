import '../core/utils/result.dart';
import '../features/running/domain/running_session_controller.dart';
import '../features/settings/domain/tracking_mode_resolver.dart';

/// Effective automatic-tracking facts reported by the platform layer.
class TrackingStatusInfo {
  const TrackingStatusInfo({
    required this.mode,
    required this.sensorAvailable,
    required this.activityPermissionGranted,
    required this.notificationsAllowed,
    required this.lastStartResult,
  });

  final TrackingMode mode;
  final bool sensorAvailable;
  final bool activityPermissionGranted;
  final bool notificationsAllowed;
  final TrackingStartResult lastStartResult;
}

enum TrackingPermissionResult { granted, denied }

/// Navigation target delivered by a notification or launch intent.
enum LaunchTarget { run, workouts, progress, workout }

class LaunchRequest {
  const LaunchRequest({
    required this.target,
    this.confirmStop = false,
    this.workoutId,
  });

  final LaunchTarget target;
  final bool confirmStop;
  final int? workoutId;
}

/// Platform-backed capabilities used by the Steps, Settings, Onboarding and
/// Run screens.
abstract class PlatformServices {
  Future<TrackingStatusInfo> trackingStatus();

  Future<bool> notificationsEnabled();

  Stream<void> trackingStatusChanges();

  Future<void> refreshTracking();

  Future<void> stopTracking();

  Future<void> stopForDataReset();

  Future<OperationResult> calibrateSteps(String dateIso, int total);

  Future<TrackingPermissionResult> requestTrackingPermissions();

  Future<bool> requestOrOpenActivityPermission();

  Future<bool> openNotificationSettings();

  Future<bool> openBatterySettings();

  Future<bool> requestNotificationPermission();

  Future<void> scheduleReminder(int hour, int minute);

  Future<void> cancelReminder();

  Future<bool> showTestNotification();

  Future<void> setKeepScreenOn(bool enabled);

  Stream<void> get stepsChanges => const Stream<void>.empty();

  Stream<LaunchRequest> get launchRequests =>
      const Stream<LaunchRequest>.empty();
}

/// Result of the exactly-once finish transaction.
class RunningFinishResult {
  const RunningFinishResult({
    required this.ok,
    this.message,
    this.durationMs = 0,
    this.stepCount,
  });

  final bool ok;
  final String? message;
  final int durationMs;
  final int? stepCount;
}

/// Environment facts the Run screen shows alongside the live snapshot.
class RunningEnvironment {
  const RunningEnvironment({
    required this.sensorAvailable,
    required this.activityPermissionGranted,
    required this.notificationsAllowed,
  });

  final bool sensorAvailable;
  final bool activityPermissionGranted;
  final bool notificationsAllowed;
}

/// Source of raw step-counter readings and a monotonic elapsed clock.
abstract class StepCounterSource {
  Future<int?> readRawSteps();

  int elapsedNowMs();
}

/// Default source used before native tracking lands: no sensor, monotonic
/// in-process clock.
class LocalStepCounterSource implements StepCounterSource {
  LocalStepCounterSource() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  Future<int?> readRawSteps() async => null;

  @override
  int elapsedNowMs() => _stopwatch.elapsedMilliseconds;
}

/// Service-facing Running operations consumed by the Run screen controller.
abstract class RunningTracker {
  Future<RunningSnapshot> getSnapshot();

  Stream<RunningSnapshot> watchSnapshots();

  Future<RunningEnvironment> environment();

  Future<OperationResult> startRun();

  Future<OperationResult> pauseRun();

  Future<OperationResult> resumeRun();

  Future<RunningFinishResult> finishRun();

  Future<OperationResult> discardRun();

  Future<RunningSnapshot> requestFinishSnapshot();

  Future<void> refresh();
}
