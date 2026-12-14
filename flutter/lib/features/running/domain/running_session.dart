import '../../running/domain/running_session_clock.dart';

/// The single durable in-progress Running session (row `id = 1`).
class RunningSession {
  const RunningSession({
    this.id = singletonId,
    this.status,
    this.startedAt,
    this.startedElapsedMs = 0,
    this.accumulatedMs = 0,
    this.durationMs = 0,
    this.lastResumedElapsedMs,
    this.stepCount = 0,
    this.startRawSteps,
    this.lastRawSteps,
    this.bootCount = -1,
    this.isInterrupted = false,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final RunningStatus? status;
  final String? startedAt;
  final int startedElapsedMs;
  final int accumulatedMs;
  final int durationMs;
  final int? lastResumedElapsedMs;
  final int stepCount;
  final int? startRawSteps;
  final int? lastRawSteps;
  final int bootCount;
  final bool isInterrupted;
  final String? createdAt;
  final String? updatedAt;

  /// The only legal primary key for the singleton session row.
  static const int singletonId = 1;
}
