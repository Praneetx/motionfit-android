import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/running/domain/cadence_tracker.dart';

/// Ported from `CadenceTrackerTest.java`: rolling 30-second cadence estimate.
void main() {
  group('CadenceTracker', () {
    test('firstReadingHasNoCadence', () {
      final tracker = CadenceTracker();
      expect(tracker.onReading(100, 0), isNull);
    });

    test('oneDeltaIsNotEnoughData', () {
      final tracker = CadenceTracker();
      expect(tracker.onReading(100, 0), isNull);
      expect(tracker.onReading(101, 3000), isNull);
    });

    test('twoDeltasAfterFiveSecondsProduceCadence', () {
      final tracker = CadenceTracker();
      expect(tracker.onReading(100, 0), isNull);
      expect(tracker.onReading(101, 3000), isNull);
      expect(tracker.onReading(102, 6000), 20);
    });

    test('duplicateReadingDoesNotResetData', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 3000);
      expect(tracker.onReading(102, 6000), 20);

      expect(tracker.onReading(102, 7000), 17);
    });

    test('cadenceDecaysToZeroAfterThirtySecondsWithoutSteps', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 3000);
      tracker.onReading(102, 6000);

      expect(tracker.cadenceAt(37000), 0);
    });

    test('resetClearsCadenceAndRequiresNewWindow', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 3000);
      tracker.onReading(102, 6000);

      tracker.reset();

      expect(tracker.cadenceAt(7000), isNull);
      expect(tracker.onReading(200, 8000), isNull);
    });

    test('windowMustBeAtLeastFiveSeconds', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 1000);
      expect(tracker.onReading(102, 4000), isNull);
      expect(tracker.onReading(103, 6000), 30);
    });

    test('decreasingRawValueResetsTheEpoch', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 3000);
      tracker.onReading(102, 6000);

      expect(tracker.onReading(10, 7000), isNull);
      expect(tracker.cadenceAt(8000), isNull);
    });

    test('oldSamplesArePrunedFromTheWindow', () {
      final tracker = CadenceTracker();
      tracker.onReading(100, 0);
      tracker.onReading(101, 1000);
      expect(tracker.onReading(102, 6000), 20);
      expect(tracker.cadenceAt(35000), 2);
    });
  });
}
