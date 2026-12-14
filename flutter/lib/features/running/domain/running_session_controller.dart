import 'running_session_clock.dart';

/// The durable Running state used for command validation.
enum RunningSessionState { none, active, paused, interrupted }

/// All user/service commands that mutate a Running session.
enum RunningCommand { start, pause, resume, finish, discard }

/// Explicit validation outcomes so repeated taps cannot silently duplicate work.
enum RunningCommandError {
  none,
  noSession,
  alreadyRunning,
  alreadyActive,
  alreadyPaused,
  sessionInterrupted,
}

class RunningCommandValidation {
  const RunningCommandValidation(this.isAllowed, this.error);

  static const RunningCommandValidation ok =
      RunningCommandValidation(true, RunningCommandError.none);

  factory RunningCommandValidation.rejected(RunningCommandError error) =>
      RunningCommandValidation(false, error);

  final bool isAllowed;
  final RunningCommandError error;
}

/// What the Running screen should render.
enum RunningSnapshotStatus { ready, running, paused, interrupted }

/// Immutable service-to-UI Running state.
class RunningSnapshot {
  const RunningSnapshot({
    required this.status,
    required this.durationMs,
    required this.stepCount,
    required this.cadence,
    required this.sensorAvailable,
    required this.foregroundTracking,
    required this.notificationsAllowed,
    required this.startedAt,
  });

  final RunningSnapshotStatus status;
  final int durationMs;
  final int? stepCount;
  final int? cadence;
  final bool sensorAvailable;
  final bool foregroundTracking;
  final bool notificationsAllowed;
  final String? startedAt;
}

/// Pure Running command rules and snapshot construction.
class RunningSessionController {
  const RunningSessionController._();

  static RunningSessionState stateOf(
    bool hasSession,
    RunningStatus? status,
    bool interrupted,
  ) {
    if (!hasSession) {
      return RunningSessionState.none;
    }
    if (interrupted) {
      return RunningSessionState.interrupted;
    }
    return status == RunningStatus.active
        ? RunningSessionState.active
        : RunningSessionState.paused;
  }

  static RunningCommandValidation validate(
    RunningCommand command,
    RunningSessionState state,
  ) {
    if (state == RunningSessionState.none) {
      return command == RunningCommand.start
          ? RunningCommandValidation.ok
          : RunningCommandValidation.rejected(
              RunningCommandError.noSession,
            );
    }

    switch (command) {
      case RunningCommand.start:
        return RunningCommandValidation.rejected(
          RunningCommandError.alreadyRunning,
        );
      case RunningCommand.pause:
        switch (state) {
          case RunningSessionState.active:
            return RunningCommandValidation.ok;
          case RunningSessionState.paused:
            return RunningCommandValidation.rejected(
              RunningCommandError.alreadyPaused,
            );
          default:
            return RunningCommandValidation.rejected(
              RunningCommandError.sessionInterrupted,
            );
        }
      case RunningCommand.resume:
        return state == RunningSessionState.active
            ? RunningCommandValidation.rejected(
                RunningCommandError.alreadyActive,
              )
            : RunningCommandValidation.ok;
      case RunningCommand.finish:
      case RunningCommand.discard:
        return RunningCommandValidation.ok;
    }
  }

  /// Builds the UI snapshot. An interrupted row stays frozen at its recorded
  /// duration and is never advanced by wall-clock downtime.
  static RunningSnapshot snapshot({
    required RunningClockState? clock,
    required int nowMs,
    required bool interrupted,
    required int? stepCount,
    required int? cadence,
    required bool sensorAvailable,
    required bool foregroundTracking,
    required bool notificationsAllowed,
    required String? startedAt,
  }) {
    if (clock == null) {
      return RunningSnapshot(
        status: RunningSnapshotStatus.ready,
        durationMs: 0,
        stepCount: null,
        cadence: null,
        sensorAvailable: sensorAvailable,
        foregroundTracking: foregroundTracking,
        notificationsAllowed: notificationsAllowed,
        startedAt: null,
      );
    }

    final RunningSnapshotStatus status;
    if (interrupted) {
      status = RunningSnapshotStatus.interrupted;
    } else if (clock.status == RunningStatus.active) {
      status = RunningSnapshotStatus.running;
    } else {
      status = RunningSnapshotStatus.paused;
    }
    final rawDuration = interrupted
        ? clock.durationMs
        : RunningSessionClock.snapshot(clock, nowMs).durationMs;
    final duration = rawDuration < 0 ? 0 : rawDuration;
    final activeCadence =
        status == RunningSnapshotStatus.running ? cadence : null;

    return RunningSnapshot(
      status: status,
      durationMs: duration,
      stepCount: stepCount,
      cadence: activeCadence,
      sensorAvailable: sensorAvailable,
      foregroundTracking: foregroundTracking,
      notificationsAllowed: notificationsAllowed,
      startedAt: startedAt,
    );
  }
}
