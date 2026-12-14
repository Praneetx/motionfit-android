import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/settings/domain/tracking_mode_resolver.dart';

/// Ported from `TrackingModeResolverTest.java`: pure contract tests for the
/// effective automatic-tracking state.
///
/// The resolver never claims active unless the foreground service was actually
/// started. A missing sensor or activity permission is unavailable; blocked
/// notifications or a rejected foreground start fall back to app-open-only.
void main() {
  TrackingMode resolve(
    bool autoEnabled,
    bool sensorAvailable,
    bool activityGranted,
    bool notificationsAllowed,
    TrackingStartResult startResult,
  ) =>
      TrackingModeResolver.resolve(
        autoStepsEnabled: autoEnabled,
        sensorAvailable: sensorAvailable,
        activityPermissionGranted: activityGranted,
        notificationsAllowed: notificationsAllowed,
        startResult: startResult,
      );

  group('TrackingModeResolver', () {
    test('autoOffIsOffEvenWhenEverythingElseIsAvailable', () {
      expect(
        resolve(false, true, true, true, TrackingStartResult.started),
        TrackingMode.off,
      );
    });

    test('foregroundServiceStartedWithPermissionsIsActive', () {
      expect(
        resolve(true, true, true, true, TrackingStartResult.started),
        TrackingMode.active,
      );
    });

    test('blockedNotificationsAreAppOpenOnly', () {
      expect(
        resolve(true, true, true, false, TrackingStartResult.notAttempted),
        TrackingMode.appOpenOnly,
      );
    });

    test('rejectedForegroundStartFallsBackToAppOpenOnly', () {
      expect(
        resolve(true, true, true, true, TrackingStartResult.rejected),
        TrackingMode.appOpenOnly,
      );
    });

    test('notYetStartedIsAppOpenOnlyRatherThanAFalseActiveClaim', () {
      expect(
        resolve(true, true, true, true, TrackingStartResult.notAttempted),
        TrackingMode.appOpenOnly,
      );
    });

    test('missingStepCounterIsUnavailable', () {
      expect(
        resolve(true, false, true, true, TrackingStartResult.notAttempted),
        TrackingMode.unavailable,
      );
    });

    test('deniedActivityRecognitionIsUnavailable', () {
      expect(
        resolve(true, true, false, true, TrackingStartResult.notAttempted),
        TrackingMode.unavailable,
      );
    });

    test('unavailableTakesPriorityOverABlockedNotification', () {
      expect(
        resolve(true, true, false, false, TrackingStartResult.rejected),
        TrackingMode.unavailable,
      );
    });
  });
}
