import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/features/goals/data/goal_repository.dart';
import 'package:motionfit/features/running/data/running_session_repository.dart';
import 'package:motionfit/features/settings/data/data_reset_repository.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';
import 'package:motionfit/features/steps/data/steps_repository.dart';
import 'package:motionfit/features/workouts/data/workout_repository.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';

import '../../support/test_database.dart';

void main() {
  late MotionfitDatabase db;
  late SettingsRepository repository;

  setUp(() async {
    db = await openTestDatabase();
    repository = SettingsRepository(db.appSettingsDao);
  });

  test('new settings default to false', () async {
    final settings = await repository.getSettings();

    expect(settings.isAutoStepsEnabled, isFalse);
    expect(settings.isOnboardingCompleted, isFalse);
    expect(await repository.isAutoStepsEnabled(), isFalse);
    expect(await repository.isOnboardingCompleted(), isFalse);
    expect(settings.reminderHour, 18);
    expect(settings.reminderMinute, 0);
    expect(settings.isReminderEnabled, isFalse);
  });

  test('auto steps enabled round trips', () async {
    expect((await repository.setAutoStepsEnabled(true)).isSuccess, isTrue);
    expect(await repository.isAutoStepsEnabled(), isTrue);
    expect((await repository.getSettings()).isAutoStepsEnabled, isTrue);

    expect((await repository.setAutoStepsEnabled(false)).isSuccess, isTrue);
    expect(await repository.isAutoStepsEnabled(), isFalse);
    expect((await repository.getSettings()).isAutoStepsEnabled, isFalse);
  });

  test('onboarding completed round trips', () async {
    expect((await repository.setOnboardingCompleted(true)).isSuccess, isTrue);
    expect(await repository.isOnboardingCompleted(), isTrue);
    expect((await repository.getSettings()).isOnboardingCompleted, isTrue);

    expect((await repository.setOnboardingCompleted(false)).isSuccess, isTrue);
    expect(await repository.isOnboardingCompleted(), isFalse);
    expect((await repository.getSettings()).isOnboardingCompleted, isFalse);
  });

  test('save reminder validates ranges and persists values', () async {
    expect((await repository.saveReminder(true, 24, 0)).isSuccess, isFalse);
    expect((await repository.saveReminder(true, 0, 60)).isSuccess, isFalse);

    expect((await repository.saveReminder(true, 7, 45)).isSuccess, isTrue);
    final settings = await repository.getSettings();
    expect(settings.isReminderEnabled, isTrue);
    expect(settings.reminderHour, 7);
    expect(settings.reminderMinute, 45);
  });

  test('malformed stored values are ignored or clamped', () async {
    await db.appSettingsDao.upsert('reminder_hour', '99');
    await db.appSettingsDao.upsert('reminder_minute', 'not-a-number');
    await db.appSettingsDao.upsert('reminder_enabled', 'TRUE');
    await db.appSettingsDao.upsert('unknown_key', 'value');

    final settings = await repository.getSettings();
    expect(settings.reminderHour, 23);
    expect(settings.reminderMinute, 0);
    expect(settings.isReminderEnabled, isTrue);
  });

  test(
    'clear all data wipes activity and restores defaults atomically',
    () async {
      final steps = StepsRepository(db, db.dailyStepsDao);
      final workouts = WorkoutRepository(db.workoutDao);
      final goals = GoalRepository(db.fitnessGoalDao);
      final running = RunningSessionRepository(db);
      final reset = DataResetRepository(db);

      await steps.saveManualTotal('2031-06-10', 4000);
      await workouts.insert(
        const Workout(
          workoutType: 'Yoga',
          workoutDate: '2031-06-10',
          durationMinutes: 20,
        ),
      );
      await goals.saveGoal(12000, 60);
      await repository.saveReminder(true, 6, 15);
      await repository.setAutoStepsEnabled(true);
      await repository.setOnboardingCompleted(true);
      await running.start('2031-06-10T10:00:00', 1000, 1, null);

      final result = await reset.clearAllData();

      expect(result.isSuccess, isTrue);
      expect(await steps.getForDate('2031-06-10'), isNull);
      expect(await workouts.getAll(), isEmpty);
      expect(await running.getSession(), isNull);

      final goal = await goals.getGoal();
      expect(goal.dailyStepGoal, 8000);
      expect(goal.dailyWorkoutMinutesGoal, 30);

      final settings = await repository.getSettings();
      expect(settings.isReminderEnabled, isFalse);
      expect(settings.reminderHour, 18);
      expect(settings.reminderMinute, 0);
      expect(settings.isAutoStepsEnabled, isFalse);
      expect(settings.isOnboardingCompleted, isFalse);
    },
  );
}
