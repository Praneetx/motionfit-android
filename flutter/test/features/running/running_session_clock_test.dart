import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/running/domain/running_session_clock.dart';

/// Ported from `RunningSessionClockTest.java`: monotonic Running clock.
void main() {
  group('RunningSessionClock', () {
    test('startCreatesAnActiveClockAtZero', () {
      final state = RunningSessionClock.start(1000);

      expect(state.status, RunningStatus.active);
      expect(state.startedElapsedMs, 1000);
      expect(state.accumulatedMs, 0);
      expect(state.lastResumedElapsedMs, 1000);
      expect(state.durationMs, 0);
    });

    test('activeSnapshotAddsElapsedTime', () {
      final state = RunningSessionClock.start(1000);

      final snapshot = RunningSessionClock.snapshot(state, 61000);

      expect(snapshot.status, RunningStatus.active);
      expect(snapshot.durationMs, 60000);
      expect(snapshot.lastResumedElapsedMs, 1000);
    });

    test('pauseFreezesElapsedTime', () {
      final running = RunningSessionClock.start(1000);

      final paused = RunningSessionClock.pause(running, 61000);

      expect(paused.status, RunningStatus.paused);
      expect(paused.accumulatedMs, 60000);
      expect(paused.lastResumedElapsedMs, isNull);
      expect(paused.durationMs, 60000);

      final later = RunningSessionClock.snapshot(paused, 121000);
      expect(later.durationMs, 60000);
    });

    test('resumeContinuesFromThePausedDuration', () {
      final running = RunningSessionClock.start(1000);
      final paused = RunningSessionClock.pause(running, 61000);
      final resumed = RunningSessionClock.resume(paused, 121000);

      expect(resumed.status, RunningStatus.active);
      expect(resumed.accumulatedMs, 60000);
      expect(resumed.lastResumedElapsedMs, 121000);

      final snapshot = RunningSessionClock.snapshot(resumed, 181000);
      expect(snapshot.durationMs, 120000);
    });

    test('pauseAndResumeAreIdempotentWhenAlreadyInThatState', () {
      final running = RunningSessionClock.start(1000);
      final paused = RunningSessionClock.pause(running, 61000);

      final pausedAgain = RunningSessionClock.pause(paused, 91000);
      expect(pausedAgain.durationMs, 60000);

      final resumed = RunningSessionClock.resume(paused, 121000);
      final resumedAgain = RunningSessionClock.resume(resumed, 151000);
      expect(
        RunningSessionClock.snapshot(resumedAgain, 181000).durationMs,
        120000,
      );
    });

    test('finishReturnsTheFinalSnapshot', () {
      final running = RunningSessionClock.start(1000);

      final finished = RunningSessionClock.finish(running, 61000);

      expect(finished.durationMs, 60000);
    });

    test('sameBootRecoveryContinuesTheActiveClock', () {
      final running = RunningSessionClock.start(1000);

      final recovered = RunningSessionClock.recover(
        running,
        121000,
        sameBoot: true,
      );

      expect(recovered.status, RunningStatus.active);
      expect(recovered.durationMs, 120000);
    });

    test('differentBootRecoveryFreezesAtTheLastSnapshot', () {
      final running = RunningSessionClock.start(1000);
      final paused = RunningSessionClock.pause(running, 61000);

      final recovered = RunningSessionClock.recover(
        paused,
        999000,
        sameBoot: false,
      );

      expect(recovered.status, RunningStatus.paused);
      expect(recovered.accumulatedMs, 60000);
      expect(recovered.durationMs, 60000);
      expect(recovered.lastResumedElapsedMs, isNull);
    });

    test('clockNeverGoesNegativeWhenNowIsBeforeLastResume', () {
      final running = RunningSessionClock.start(1000);

      final snapshot = RunningSessionClock.snapshot(running, 500);

      expect(snapshot.durationMs, 0);
    });
  });
}
