/// Effective automatic-tracking state shown to the user.
///
/// There is deliberately no vague "on" state: active requires a running
/// foreground service with a visible notification.
enum TrackingMode { off, active, appOpenOnly, unavailable }

/// Result of the most recent attempt to promote the tracking service.
enum TrackingStartResult { notAttempted, started, rejected }

/// Pure resolution of the automatic-tracking state.
class TrackingModeResolver {
  const TrackingModeResolver._();

  static TrackingMode resolve({
    required bool autoStepsEnabled,
    required bool sensorAvailable,
    required bool activityPermissionGranted,
    required bool notificationsAllowed,
    required TrackingStartResult startResult,
  }) {
    if (!autoStepsEnabled) {
      return TrackingMode.off;
    }
    if (!sensorAvailable || !activityPermissionGranted) {
      return TrackingMode.unavailable;
    }
    if (!notificationsAllowed) {
      return TrackingMode.appOpenOnly;
    }
    return startResult == TrackingStartResult.started
        ? TrackingMode.active
        : TrackingMode.appOpenOnly;
  }
}
