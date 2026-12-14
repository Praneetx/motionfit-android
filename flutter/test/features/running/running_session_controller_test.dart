import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/running/domain/running_session_clock.dart';
import 'package:motionfit/features/running/domain/running_session_controller.dart';

/// Ported from `RunningSessionControllerTest.java`: Running command validation
/// and snapshots.
void main() {
  void assertRejected(
    RunningCommandValidation validation,
    RunningCommandError expected,
  ) {
    expect(validation.isAllowed, isFalse);
    expect(validation.error, expected);
  }

  group('RunningSessionController', () {
    test('startIsAllowedOnlyWhenNoSessionExists', () {
      expect(
        RunningSessionController.validate(
          RunningCommand.start,
          RunningSessionState.none,
        ).isAllowed,
        isTrue,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.start,
          RunningSessionState.active,
        ),
        RunningCommandError.alreadyRunning,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.start,
          RunningSessionState.paused,
        ),
        RunningCommandError.alreadyRunning,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.start,
          RunningSessionState.interrupted,
        ),
        RunningCommandError.alreadyRunning,
      );
    });

    test('pauseIsAllowedOnlyWhileActive', () {
      expect(
        RunningSessionController.validate(
          RunningCommand.pause,
          RunningSessionState.active,
        ).isAllowed,
        isTrue,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.pause,
          RunningSessionState.paused,
        ),
        RunningCommandError.alreadyPaused,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.pause,
          RunningSessionState.interrupted,
        ),
        RunningCommandError.sessionInterrupted,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.pause,
          RunningSessionState.none,
        ),
        RunningCommandError.noSession,
      );
    });

    test('resumeIsAllowedAfterPauseOrInterruption', () {
      expect(
        RunningSessionController.validate(
          RunningCommand.resume,
          RunningSessionState.paused,
        ).isAllowed,
        isTrue,
      );
      expect(
        RunningSessionController.validate(
          RunningCommand.resume,
          RunningSessionState.interrupted,
        ).isAllowed,
        isTrue,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.resume,
          RunningSessionState.active,
        ),
        RunningCommandError.alreadyActive,
      );
      assertRejected(
        RunningSessionController.validate(
          RunningCommand.resume,
          RunningSessionState.none,
        ),
        RunningCommandError.noSession,
      );
    });

    test('finishAndDiscardRequireAnExistingSession', () {
      for (final command in [RunningCommand.finish, RunningCommand.discard]) {
        expect(
          RunningSessionController.validate(
            command,
            RunningSessionState.active,
          ).isAllowed,
          isTrue,
        );
        expect(
          RunningSessionController.validate(
            command,
            RunningSessionState.paused,
          ).isAllowed,
          isTrue,
        );
        expect(
          RunningSessionController.validate(
            command,
            RunningSessionState.interrupted,
          ).isAllowed,
          isTrue,
        );
        assertRejected(
          RunningSessionController.validate(command, RunningSessionState.none),
          RunningCommandError.noSession,
        );
      }
    });

    test('repeatedTransitionsUseExplicitErrorCodes', () {
      final pausedAgain = RunningSessionController.validate(
        RunningCommand.pause,
        RunningSessionState.paused,
      ).error;
      final resumedAgain = RunningSessionController.validate(
        RunningCommand.resume,
        RunningSessionState.active,
      ).error;
      final secondStart = RunningSessionController.validate(
        RunningCommand.start,
        RunningSessionState.active,
      ).error;

      expect(pausedAgain, RunningCommandError.alreadyPaused);
      expect(resumedAgain, RunningCommandError.alreadyActive);
      expect(secondStart, RunningCommandError.alreadyRunning);
    });

    test('interruptedSessionMapsToRecoveryState', () {
      expect(
        RunningSessionController.stateOf(true, RunningStatus.active, true),
        RunningSessionState.interrupted,
      );
      expect(
        RunningSessionController.stateOf(true, RunningStatus.paused, false),
        RunningSessionState.paused,
      );
      expect(
        RunningSessionController.stateOf(false, null, false),
        RunningSessionState.none,
      );
    });

    test('activeSnapshotUsesMonotonicDuration', () {
      final clock = RunningSessionClock.start(1000);

      final snapshot = RunningSessionController.snapshot(
        clock: clock,
        nowMs: 61000,
        interrupted: false,
        stepCount: 12,
        cadence: 84,
        sensorAvailable: true,
        foregroundTracking: true,
        notificationsAllowed: true,
        startedAt: '2031-08-10T23:50:00',
      );

      expect(snapshot.status, RunningSnapshotStatus.running);
      expect(snapshot.durationMs, 60000);
      expect(snapshot.stepCount, 12);
      expect(snapshot.cadence, 84);
      expect(snapshot.foregroundTracking, isTrue);
    });

    test('pausedAndInterruptedSnapshotsStayFrozen', () {
      final running = RunningSessionClock.start(1000);
      final paused = RunningSessionClock.pause(running, 61000);

      final pausedSnapshot = RunningSessionController.snapshot(
        clock: paused,
        nowMs: 121000,
        interrupted: false,
        stepCount: null,
        cadence: null,
        sensorAvailable: false,
        foregroundTracking: false,
        notificationsAllowed: false,
        startedAt: null,
      );
      final interruptedSnapshot = RunningSessionController.snapshot(
        clock: paused,
        nowMs: 121000,
        interrupted: true,
        stepCount: null,
        cadence: null,
        sensorAvailable: false,
        foregroundTracking: false,
        notificationsAllowed: false,
        startedAt: null,
      );

      expect(pausedSnapshot.status, RunningSnapshotStatus.paused);
      expect(pausedSnapshot.durationMs, 60000);
      expect(pausedSnapshot.stepCount, isNull);
      expect(pausedSnapshot.cadence, isNull);

      expect(interruptedSnapshot.status, RunningSnapshotStatus.interrupted);
      expect(interruptedSnapshot.durationMs, 60000);
    });

    test('noSessionProducesReadySnapshot', () {
      final snapshot = RunningSessionController.snapshot(
        clock: null,
        nowMs: 61000,
        interrupted: false,
        stepCount: null,
        cadence: null,
        sensorAvailable: true,
        foregroundTracking: false,
        notificationsAllowed: false,
        startedAt: null,
      );

      expect(snapshot.status, RunningSnapshotStatus.ready);
      expect(snapshot.durationMs, 0);
      expect(snapshot.stepCount, isNull);
      expect(snapshot.cadence, isNull);
    });
  });
}
