/// Whether the Running timer is currently accumulating time.
enum RunningStatus { active, paused }

/// Immutable Running timer snapshot.
///
/// All times are elapsedRealtime() milliseconds, except accumulated/duration,
/// which are durations. [lastResumedElapsedMs] is null while paused.
class RunningClockState {
  const RunningClockState({
    required this.status,
    required this.startedElapsedMs,
    required this.accumulatedMs,
    required this.lastResumedElapsedMs,
    required this.durationMs,
  });

  final RunningStatus status;
  final int startedElapsedMs;
  final int accumulatedMs;
  final int? lastResumedElapsedMs;
  final int durationMs;

  RunningClockState copyWith({
    RunningStatus? status,
    int? startedElapsedMs,
    int? accumulatedMs,
    int? lastResumedElapsedMs,
    bool clearLastResumed = false,
    int? durationMs,
  }) {
    return RunningClockState(
      status: status ?? this.status,
      startedElapsedMs: startedElapsedMs ?? this.startedElapsedMs,
      accumulatedMs: accumulatedMs ?? this.accumulatedMs,
      lastResumedElapsedMs: clearLastResumed
          ? null
          : (lastResumedElapsedMs ?? this.lastResumedElapsedMs),
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

/// Pure monotonic Running clock rules.
class RunningSessionClock {
  const RunningSessionClock._();

  static const int _maxInt64 = 0x7fffffffffffffff;

  static RunningClockState start(int nowMs) {
    final now = nowMs < 0 ? 0 : nowMs;
    return RunningClockState(
      status: RunningStatus.active,
      startedElapsedMs: now,
      accumulatedMs: 0,
      lastResumedElapsedMs: now,
      durationMs: 0,
    );
  }

  static RunningClockState snapshot(RunningClockState state, int nowMs) {
    if (state.status != RunningStatus.active) {
      return state.copyWith(
        durationMs: state.accumulatedMs < 0 ? 0 : state.accumulatedMs,
      );
    }
    final lastResumed = state.lastResumedElapsedMs;
    if (lastResumed == null) {
      return state.copyWith(
        durationMs: state.accumulatedMs < 0 ? 0 : state.accumulatedMs,
      );
    }
    final elapsed = nowMs - lastResumed < 0 ? 0 : nowMs - lastResumed;
    final accumulated = state.accumulatedMs < 0 ? 0 : state.accumulatedMs;
    final duration = _safeAdd(accumulated, elapsed);
    return state.copyWith(durationMs: duration);
  }

  static RunningClockState pause(RunningClockState state, int nowMs) {
    if (state.status != RunningStatus.active) {
      return snapshot(state, nowMs);
    }
    final accumulated = snapshot(state, nowMs).durationMs;
    return state.copyWith(
      status: RunningStatus.paused,
      accumulatedMs: accumulated,
      clearLastResumed: true,
      durationMs: accumulated,
    );
  }

  static RunningClockState resume(RunningClockState state, int nowMs) {
    if (state.status != RunningStatus.paused) {
      return snapshot(state, nowMs);
    }
    return state.copyWith(
      status: RunningStatus.active,
      lastResumedElapsedMs: nowMs < 0 ? 0 : nowMs,
      durationMs: state.accumulatedMs < 0 ? 0 : state.accumulatedMs,
    );
  }

  /// Returns the final snapshot used by the save transaction.
  static RunningClockState finish(RunningClockState state, int nowMs) =>
      snapshot(state, nowMs);

  /// Restores a persisted session. After a reboot it is frozen and the UI must
  /// offer explicit Resume/Finish/Discard choices.
  static RunningClockState recover(
    RunningClockState state,
    int nowMs, {
    required bool sameBoot,
  }) {
    if (sameBoot) {
      return snapshot(state, nowMs);
    }
    final frozen = state.durationMs < 0 ? 0 : state.durationMs;
    return state.copyWith(
      status: RunningStatus.paused,
      accumulatedMs: frozen,
      clearLastResumed: true,
      durationMs: frozen,
    );
  }

  static int _safeAdd(int left, int right) {
    if (right > 0 && left > _maxInt64 - right) {
      return _maxInt64;
    }
    return left + right;
  }
}
