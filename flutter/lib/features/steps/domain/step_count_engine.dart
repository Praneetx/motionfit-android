/// Where a daily step total came from.
///
/// The wire values are the exact strings stored in `daily_steps.source`.
enum StepSource {
  manual('manual'),
  sensor('sensor'),
  sensorAdjusted('sensor_adjusted');

  const StepSource(this.wireValue);

  final String wireValue;

  /// Unknown/legacy values are treated as a manual total, never as sensor data.
  static StepSource fromWireValue(String? value) {
    for (final source in StepSource.values) {
      if (source.wireValue == value) {
        return source;
      }
    }
    return StepSource.manual;
  }
}

/// How a pure step decision should be persisted.
enum StepWriteMode {
  /// Duplicate or zero reading: no database write is needed.
  none,

  /// Add [StepUpdate.stepsDelta] to the current total and move the checkpoint.
  delta,

  /// Replace the total with [StepUpdate.state] steps (insert/calibration/day rollover).
  absolute,
}

/// Immutable snapshot of one day's persisted step state.
class StepDayState {
  const StepDayState(
    this.dateIso,
    this.steps,
    this.lastRawSensor,
    this.source,
  );

  final String dateIso;
  final int steps;
  final int? lastRawSensor;
  final StepSource source;

  StepDayState copyWith({
    String? dateIso,
    int? steps,
    int? lastRawSensor,
    StepSource? source,
  }) {
    return StepDayState(
      dateIso ?? this.dateIso,
      steps ?? this.steps,
      lastRawSensor ?? this.lastRawSensor,
      source ?? this.source,
    );
  }
}

/// Immutable result of applying one raw sensor reading.
class StepUpdate {
  const StepUpdate({
    required this.state,
    required this.writeMode,
    required this.stepsDelta,
    required this.expectedLastRawSensor,
    required this.dayChanged,
    required this.resetDetected,
    required this.sourceChanged,
  });

  final StepDayState state;
  final StepWriteMode writeMode;
  final int stepsDelta;
  final int? expectedLastRawSensor;
  final bool dayChanged;
  final bool resetDetected;
  final bool sourceChanged;

  bool get writeRequired => writeMode != StepWriteMode.none;
}

/// Pure rules for applying TYPE_STEP_COUNTER readings to a daily total.
class StepCountEngine {
  const StepCountEngine._();

  static const int _intMax = 0x7fffffff;

  /// Applies a reading for [todayIso]. A date change starts the new day at zero.
  static StepUpdate applyReading(
    StepDayState? previous,
    int raw,
    String todayIso, {
    bool carryPreviousCheckpoint = false,
  }) {
    final safeRaw = raw < 0 ? 0 : raw;

    if (previous == null) {
      return StepUpdate(
        state: StepDayState(todayIso, 0, safeRaw, StepSource.sensor),
        writeMode: StepWriteMode.absolute,
        stepsDelta: 0,
        expectedLastRawSensor: null,
        dayChanged: true,
        resetDetected: false,
        sourceChanged: false,
      );
    }

    if (previous.dateIso != todayIso) {
      final checkpoint = previous.lastRawSensor;
      final carry = carryPreviousCheckpoint &&
          checkpoint != null &&
          todayIso.compareTo(previous.dateIso) > 0 &&
          safeRaw >= checkpoint;
      final newSteps = carry ? _toSteps(safeRaw - checkpoint) : 0;
      return StepUpdate(
        state: StepDayState(todayIso, newSteps, safeRaw, StepSource.sensor),
        writeMode: StepWriteMode.absolute,
        stepsDelta: newSteps,
        expectedLastRawSensor: null,
        dayChanged: true,
        resetDetected: false,
        sourceChanged: previous.source != StepSource.sensor,
      );
    }

    final checkpoint = previous.lastRawSensor;
    if (checkpoint == null) {
      final state = previous.copyWith(
        lastRawSensor: safeRaw,
        source: StepSource.sensorAdjusted,
      );
      return StepUpdate(
        state: state,
        writeMode: StepWriteMode.delta,
        stepsDelta: 0,
        expectedLastRawSensor: null,
        dayChanged: false,
        resetDetected: false,
        sourceChanged: previous.source != StepSource.sensorAdjusted,
      );
    }

    if (safeRaw < checkpoint) {
      return StepUpdate(
        state: previous.copyWith(lastRawSensor: safeRaw),
        writeMode: StepWriteMode.delta,
        stepsDelta: 0,
        expectedLastRawSensor: checkpoint,
        dayChanged: false,
        resetDetected: true,
        sourceChanged: false,
      );
    }

    if (safeRaw == checkpoint) {
      return StepUpdate(
        state: previous,
        writeMode: StepWriteMode.none,
        stepsDelta: 0,
        expectedLastRawSensor: checkpoint,
        dayChanged: false,
        resetDetected: false,
        sourceChanged: false,
      );
    }

    final nextSteps = _addSteps(previous.steps, safeRaw - checkpoint);
    final appliedDelta = nextSteps - previous.steps;
    final source = previous.source == StepSource.manual
        ? StepSource.sensorAdjusted
        : previous.source;
    return StepUpdate(
      state: previous.copyWith(
        steps: nextSteps,
        lastRawSensor: safeRaw,
        source: source,
      ),
      writeMode: StepWriteMode.delta,
      stepsDelta: appliedDelta,
      expectedLastRawSensor: checkpoint,
      dayChanged: false,
      resetDetected: false,
      sourceChanged: source != previous.source,
    );
  }

  /// Applies an explicit user total.
  static StepUpdate calibrate(
    StepDayState? previous,
    int total,
    int? rawNow,
    String todayIso,
  ) {
    final safeTotal = total < 0 ? 0 : total;
    final safeRaw = rawNow == null ? null : (rawNow < 0 ? 0 : rawNow);
    final source = safeRaw == null
        ? StepSource.manual
        : StepSource.sensorAdjusted;
    final sameDay = previous?.dateIso == todayIso;
    return StepUpdate(
      state: StepDayState(todayIso, safeTotal, safeRaw, source),
      writeMode: StepWriteMode.absolute,
      stepsDelta: 0,
      expectedLastRawSensor: sameDay ? previous?.lastRawSensor : null,
      dayChanged: !sameDay,
      resetDetected: false,
      sourceChanged: previous?.source != source,
    );
  }

  static int _addSteps(int current, int delta) {
    if (delta <= 0) {
      return current < 0 ? 0 : current;
    }
    if (delta >= _intMax) {
      return _intMax;
    }
    final total = current + delta;
    return total > _intMax ? _intMax : total;
  }

  static int _toSteps(int value) {
    if (value < 0) {
      return 0;
    }
    return value > _intMax ? _intMax : value;
  }
}
