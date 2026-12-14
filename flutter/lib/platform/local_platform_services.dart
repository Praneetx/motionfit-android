import 'dart:async';

import '../core/utils/result.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/domain/tracking_mode_resolver.dart';
import '../features/steps/data/steps_repository.dart';
import 'platform_services.dart';

/// Fallback platform layer with no native services: manual tracking only,
/// local calibration and no-op reminders.
class LocalPlatformServices implements PlatformServices {
  LocalPlatformServices({
    required this.settingsRepository,
    required this.stepsRepository,
  });

  final SettingsRepository settingsRepository;
  final StepsRepository stepsRepository;

  bool sensorAvailable = false;
  bool activityPermissionGranted = false;
  bool notificationsAllowed = true;
  TrackingStartResult lastStartResult = TrackingStartResult.notAttempted;
  bool reminderScheduled = false;

  @override
  Future<TrackingStatusInfo> trackingStatus() async {
    final autoEnabled = await settingsRepository.isAutoStepsEnabled();
    final mode = TrackingModeResolver.resolve(
      autoStepsEnabled: autoEnabled,
      sensorAvailable: sensorAvailable,
      activityPermissionGranted: activityPermissionGranted,
      notificationsAllowed: notificationsAllowed,
      startResult: lastStartResult,
    );
    return TrackingStatusInfo(
      mode: mode,
      sensorAvailable: sensorAvailable,
      activityPermissionGranted: activityPermissionGranted,
      notificationsAllowed: notificationsAllowed,
      lastStartResult: lastStartResult,
    );
  }

  @override
  Future<bool> notificationsEnabled() async => notificationsAllowed;

  @override
  Stream<void> trackingStatusChanges() => const Stream<void>.empty();

  @override
  Future<void> refreshTracking() async {}

  @override
  Future<void> stopTracking() async {}

  @override
  Future<void> stopForDataReset() async {
    reminderScheduled = false;
  }

  @override
  Future<OperationResult> calibrateSteps(String dateIso, int total) =>
      stepsRepository.calibrate(dateIso, total, null);

  @override
  Future<TrackingPermissionResult> requestTrackingPermissions() async {
    if (!sensorAvailable) {
      return TrackingPermissionResult.denied;
    }
    activityPermissionGranted = true;
    return TrackingPermissionResult.granted;
  }

  @override
  Future<bool> requestOrOpenActivityPermission() async {
    activityPermissionGranted = true;
    return true;
  }

  @override
  Future<bool> openNotificationSettings() async => true;

  @override
  Future<bool> openBatterySettings() async => true;

  @override
  Future<bool> requestNotificationPermission() async => notificationsAllowed;

  @override
  Future<void> scheduleReminder(int hour, int minute) async {
    reminderScheduled = true;
  }

  @override
  Future<void> cancelReminder() async {
    reminderScheduled = false;
  }

  @override
  Future<bool> showTestNotification() async => notificationsAllowed;

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Stream<void> get stepsChanges => const Stream<void>.empty();

  @override
  Stream<LaunchRequest> get launchRequests =>
      const Stream<LaunchRequest>.empty();
}
