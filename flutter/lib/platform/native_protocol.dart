import 'package:flutter/services.dart';

import '../features/running/domain/running_session_controller.dart';
import '../features/settings/domain/tracking_mode_resolver.dart';
import 'platform_services.dart';

const MethodChannel motionfitPlatformChannel = MethodChannel(
  'io.github.praneetx.motionfit/platform',
);

const EventChannel motionfitEventChannel = EventChannel(
  'io.github.praneetx.motionfit/events',
);

int readInt(Object? value, [int fallback = 0]) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return fallback;
}

int? readNullableInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

bool readBool(Object? value, [bool fallback = false]) {
  return value is bool ? value : fallback;
}

TrackingMode parseTrackingMode(Object? value) {
  return switch (value) {
    'active' => TrackingMode.active,
    'appOpenOnly' => TrackingMode.appOpenOnly,
    'unavailable' => TrackingMode.unavailable,
    _ => TrackingMode.off,
  };
}

TrackingStartResult parseTrackingStartResult(Object? value) {
  return switch (value) {
    'started' => TrackingStartResult.started,
    'rejected' => TrackingStartResult.rejected,
    _ => TrackingStartResult.notAttempted,
  };
}

TrackingStatusInfo parseTrackingStatus(Map<String, dynamic> map) {
  return TrackingStatusInfo(
    mode: parseTrackingMode(map['mode']),
    sensorAvailable: readBool(map['sensorAvailable']),
    activityPermissionGranted: readBool(map['activityPermissionGranted']),
    notificationsAllowed: readBool(map['notificationsAllowed']),
    lastStartResult: parseTrackingStartResult(map['lastStartResult']),
  );
}

RunningSnapshotStatus parseRunningStatus(Object? value) {
  return switch (value) {
    'running' => RunningSnapshotStatus.running,
    'paused' => RunningSnapshotStatus.paused,
    'interrupted' => RunningSnapshotStatus.interrupted,
    _ => RunningSnapshotStatus.ready,
  };
}

RunningSnapshot parseRunningSnapshot(Map<String, dynamic> map) {
  return RunningSnapshot(
    status: parseRunningStatus(map['status']),
    durationMs: readInt(map['durationMs']),
    stepCount: readNullableInt(map['stepCount']),
    cadence: readNullableInt(map['cadence']),
    sensorAvailable: readBool(map['sensorAvailable']),
    foregroundTracking: readBool(map['foregroundTracking']),
    notificationsAllowed: readBool(map['notificationsAllowed']),
    startedAt: map['startedAt'] is String ? map['startedAt'] as String : null,
  );
}

RunningEnvironment parseRunningEnvironment(Map<String, dynamic> map) {
  return RunningEnvironment(
    sensorAvailable: readBool(map['sensorAvailable']),
    activityPermissionGranted: readBool(map['activityPermissionGranted']),
    notificationsAllowed: readBool(map['notificationsAllowed']),
  );
}
