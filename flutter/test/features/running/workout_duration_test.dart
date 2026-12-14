import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/running/domain/workout_duration.dart';

/// Ported from `WorkoutDurationTest.java`: exact Running duration conversion.
void main() {
  group('WorkoutDuration', () {
    test('secondsUsesOneSecondMinimum', () {
      expect(WorkoutDuration.seconds(0), 1);
      expect(WorkoutDuration.seconds(-100), 1);
      expect(WorkoutDuration.seconds(999), 1);
      expect(WorkoutDuration.seconds(1000), 1);
    });

    test('secondsRoundsToNearestSecond', () {
      expect(WorkoutDuration.seconds(1499), 1);
      expect(WorkoutDuration.seconds(1500), 2);
      expect(WorkoutDuration.seconds(60400), 60);
      expect(WorkoutDuration.seconds(60500), 61);
    });

    test('minutesRoundUpWithOneMinuteMinimum', () {
      expect(WorkoutDuration.minutes(0), 1);
      expect(WorkoutDuration.minutes(1), 1);
      expect(WorkoutDuration.minutes(60), 1);
      expect(WorkoutDuration.minutes(61), 2);
      expect(WorkoutDuration.minutes(120), 2);
      expect(WorkoutDuration.minutes(121), 3);
    });
  });
}
