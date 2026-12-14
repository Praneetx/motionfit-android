import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/steps/domain/step_count_engine.dart';

/// Ported from `StepCountEngineTest.java`: contract tests for the pure daily
/// step rules.
void main() {
  const today = '2026-10-25';
  const yesterday = '2026-10-24';

  StepDayState state(String date, int steps, int? raw, StepSource source) =>
      StepDayState(date, steps, raw, source);

  StepUpdate read(StepDayState? previous, int raw) =>
      StepCountEngine.applyReading(previous, raw, today);

  group('StepCountEngine', () {
    test('firstReadingStartsAtZeroAndStoresCheckpoint', () {
      final update = read(null, 1000);

      expect(update.writeRequired, isTrue);
      expect(update.writeMode, StepWriteMode.absolute);
      expect(update.stepsDelta, 0);
      expect(update.expectedLastRawSensor, isNull);
      expect(update.dayChanged, isTrue);
      expect(update.resetDetected, isFalse);
      expect(update.state.dateIso, today);
      expect(update.state.steps, 0);
      expect(update.state.lastRawSensor, 1000);
      expect(update.state.source, StepSource.sensor);
    });

    test('laterReadingAddsExactlyTheDeltaAndExposesOldCheckpoint', () {
      final before = state(today, 0, 1000, StepSource.sensor);

      final update = read(before, 1010);

      expect(update.writeRequired, isTrue);
      expect(update.writeMode, StepWriteMode.delta);
      expect(update.stepsDelta, 10);
      expect(update.expectedLastRawSensor, 1000);
      expect(update.state.steps, 10);
      expect(update.state.lastRawSensor, 1010);
      expect(update.resetDetected, isFalse);
    });

    test('duplicateReadingWritesNothing', () {
      final before = state(today, 10, 1010, StepSource.sensor);

      final update = read(before, 1010);

      expect(update.writeRequired, isFalse);
      expect(update.writeMode, StepWriteMode.none);
      expect(update.stepsDelta, 0);
      expect(update.expectedLastRawSensor, 1010);
      expect(update.state.steps, 10);
      expect(update.state.lastRawSensor, 1010);
      expect(update.dayChanged, isFalse);
      expect(update.sourceChanged, isFalse);
    });

    test('decreasingReadingPreservesTotalAndRebases', () {
      final before = state(today, 500, 1000, StepSource.sensor);

      final update = read(before, 900);

      expect(update.writeRequired, isTrue);
      expect(update.writeMode, StepWriteMode.delta);
      expect(update.stepsDelta, 0);
      expect(update.resetDetected, isTrue);
      expect(update.state.steps, 500);
      expect(update.state.lastRawSensor, 900);
    });

    test('staleCheckpointConflictIsRecomputedFromTheCurrentRow', () {
      final loaded = state(today, 100, 2000, StepSource.sensor);
      final pending = read(loaded, 2010);
      expect(pending.expectedLastRawSensor, 2000);

      // A calibration landed before the pending update. Retrying from the
      // reloaded row adds only the new delta and never overwrites the total.
      final current = state(today, 5000, 2005, StepSource.sensorAdjusted);
      final retry = read(current, 2010);

      expect(retry.stepsDelta, 5);
      expect(retry.state.steps, 5005);
      expect(retry.state.lastRawSensor, 2010);
    });

    test('continuousMidnightRolloverUsesGapSincePreviousCheckpoint', () {
      final yesterdayState = state(yesterday, 500, 1000, StepSource.sensor);

      final update = StepCountEngine.applyReading(
        yesterdayState,
        1100,
        today,
        carryPreviousCheckpoint: true,
      );

      expect(update.dayChanged, isTrue);
      expect(update.writeMode, StepWriteMode.absolute);
      expect(update.stepsDelta, 100);
      expect(update.state.dateIso, today);
      expect(update.state.steps, 100);
      expect(update.state.lastRawSensor, 1100);
      expect(update.state.source, StepSource.sensor);
    });

    test('midnightWithoutContinuousCheckpointStartsAtZero', () {
      final yesterdayState = state(yesterday, 500, 1000, StepSource.sensor);

      final update = read(yesterdayState, 1100);

      expect(update.dayChanged, isTrue);
      expect(update.stepsDelta, 0);
      expect(update.state.steps, 0);
      expect(update.state.lastRawSensor, 1100);
    });

    test('newDayWithoutCheckpointStartsAtZero', () {
      final yesterdayState = state(yesterday, 500, null, StepSource.manual);

      final update = StepCountEngine.applyReading(
        yesterdayState,
        1100,
        today,
        carryPreviousCheckpoint: true,
      );

      expect(update.dayChanged, isTrue);
      expect(update.state.steps, 0);
      expect(update.state.lastRawSensor, 1100);
    });

    test('newDayWithDecreaseStartsAtZero', () {
      final yesterdayState = state(yesterday, 500, 1000, StepSource.sensor);

      final update = StepCountEngine.applyReading(
        yesterdayState,
        500,
        today,
        carryPreviousCheckpoint: true,
      );

      expect(update.dayChanged, isTrue);
      expect(update.resetDetected, isFalse);
      expect(update.state.steps, 0);
      expect(update.state.lastRawSensor, 500);
    });

    test('backwardsDateChangeNeverSubtractsSteps', () {
      final tomorrow = state(today, 500, 1000, StepSource.sensor);

      final update = StepCountEngine.applyReading(
        tomorrow,
        1200,
        yesterday,
        carryPreviousCheckpoint: true,
      );

      expect(update.dayChanged, isTrue);
      expect(update.state.dateIso, yesterday);
      expect(update.state.steps, 0);
      expect(update.state.lastRawSensor, 1200);
    });

    test('manualRowGetsCheckpointWithoutLosingTotal', () {
      final before = state(today, 5000, null, StepSource.manual);

      final update = read(before, 10000);

      expect(update.writeRequired, isTrue);
      expect(update.writeMode, StepWriteMode.delta);
      expect(update.stepsDelta, 0);
      expect(update.expectedLastRawSensor, isNull);
      expect(update.sourceChanged, isTrue);
      expect(update.state.steps, 5000);
      expect(update.state.lastRawSensor, 10000);
      expect(update.state.source, StepSource.sensorAdjusted);
    });

    test('calibrationSetsCheckpointAndFutureDeltaContinues', () {
      final before = state(today, 200, 10000, StepSource.sensor);

      final calibrated = StepCountEngine.calibrate(before, 5000, 10000, today);
      expect(calibrated.writeMode, StepWriteMode.absolute);
      expect(calibrated.expectedLastRawSensor, 10000);
      expect(calibrated.state.steps, 5000);
      expect(calibrated.state.lastRawSensor, 10000);
      expect(calibrated.state.source, StepSource.sensorAdjusted);

      final next = read(calibrated.state, 10010);
      expect(next.writeMode, StepWriteMode.delta);
      expect(next.stepsDelta, 10);
      expect(next.state.steps, 5010);
      expect(next.state.source, StepSource.sensorAdjusted);
    });

    test('calibrationWithoutRawClearsCheckpoint', () {
      final before = state(today, 200, 10000, StepSource.sensor);

      final update = StepCountEngine.calibrate(before, 5000, null, today);

      expect(update.state.steps, 5000);
      expect(update.state.lastRawSensor, isNull);
      expect(update.state.source, StepSource.manual);
    });

    test('autoOffManualTotalSurvivesFirstSensorReading', () {
      final manual = state(today, 5000, null, StepSource.manual);

      final firstSensor = read(manual, 10000);
      expect(firstSensor.state.steps, 5000);
      expect(firstSensor.state.source, StepSource.sensorAdjusted);

      final next = read(firstSensor.state, 10010);
      expect(next.state.steps, 5010);
    });

    test('calibrationWithoutPreviousCreatesManualState', () {
      final update = StepCountEngine.calibrate(null, 5000, null, today);

      expect(update.dayChanged, isTrue);
      expect(update.state.dateIso, today);
      expect(update.state.steps, 5000);
      expect(update.state.lastRawSensor, isNull);
      expect(update.state.source, StepSource.manual);
    });

    test('calibrationNeverStoresANegativeTotal', () {
      final update = StepCountEngine.calibrate(null, -500, null, today);

      expect(update.state.steps, 0);
      expect(update.state.source, StepSource.manual);
    });

    test('normalDeltaKeepsAdjustedSource', () {
      final before = state(today, 5000, 10000, StepSource.sensorAdjusted);

      final update = read(before, 10010);

      expect(update.state.source, StepSource.sensorAdjusted);
      expect(update.sourceChanged, isFalse);
    });

    test('negativeRawIsClampedToZero', () {
      final update = read(null, -50);

      expect(update.state.lastRawSensor, 0);
      expect(update.state.steps, 0);
    });

    test('largeGapAddsWholeDeltaWithoutOverflow', () {
      final before = state(today, 100, 1000, StepSource.sensor);

      final update = read(before, 100000);

      expect(update.stepsDelta, 99000);
      expect(update.state.steps, 99100);
      expect(update.state.lastRawSensor, 100000);
    });

    test('hugeDeltaDoesNotOverflow', () {
      const longMax = 0x7fffffffffffffff;
      const intMax = 0x7fffffff;
      final before = state(today, 0, 0, StepSource.sensor);

      final update = read(before, longMax);

      expect(update.state.steps, intMax);
      expect(update.stepsDelta, intMax);
      expect(update.state.lastRawSensor, longMax);
    });

    test('sourceWireValuesRoundTrip', () {
      expect(StepSource.manual.wireValue, 'manual');
      expect(StepSource.sensor.wireValue, 'sensor');
      expect(StepSource.sensorAdjusted.wireValue, 'sensor_adjusted');
      expect(
        StepSource.fromWireValue('sensor_adjusted'),
        StepSource.sensorAdjusted,
      );
      expect(StepSource.fromWireValue('unexpected'), StepSource.manual);
      expect(StepSource.fromWireValue(null), StepSource.manual);
    });
  });
}
