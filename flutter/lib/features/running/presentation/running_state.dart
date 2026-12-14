import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../platform/platform_services.dart';
import '../domain/running_session_controller.dart';

part 'running_state.freezed.dart';

/// Exact duration and steps saved by a successful stop.
class RunningSummary {
  const RunningSummary({required this.durationMs, this.stepCount});

  final int durationMs;
  final int? stepCount;
}

/// The frozen confirmation values shown before Stop and Save.
class RunningStopConfirmation {
  const RunningStopConfirmation({
    required this.durationMs,
    required this.stepCount,
    required this.interrupted,
  });

  final int durationMs;
  final int? stepCount;
  final bool interrupted;
}

/// A terminal problem that needs the Retry action.
class RunningScreenError {
  const RunningScreenError({required this.title, required this.body});

  final String title;
  final String body;
}

/// UI-directed command outcome; the screen turns it into a toast/announcement.
enum RunningFeedback {
  saved,
  couldNotStart,
  actionFailed,
  couldNotSave,
  couldNotDiscard,
  discarded,
}

const RunningSnapshot _initialSnapshot = RunningSnapshot(
  status: RunningSnapshotStatus.ready,
  durationMs: 0,
  stepCount: null,
  cadence: null,
  sensorAvailable: false,
  foregroundTracking: false,
  notificationsAllowed: false,
  startedAt: null,
);

const RunningEnvironment _initialEnvironment = RunningEnvironment(
  sensorAvailable: false,
  activityPermissionGranted: false,
  notificationsAllowed: false,
);

@freezed
abstract class RunningUiState with _$RunningUiState {
  const factory RunningUiState({
    @Default(_initialSnapshot) RunningSnapshot snapshot,
    @Default(false) bool connected,
    @Default(false) bool finishing,
    RunningSummary? summary,
    RunningScreenError? error,
    RunningStopConfirmation? stopConfirmation,
    @Default(false) bool discardConfirmation,
    @Default(_initialEnvironment) RunningEnvironment environment,
  }) = _RunningUiState;
}
