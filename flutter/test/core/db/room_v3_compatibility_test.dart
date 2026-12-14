import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/features/goals/data/goal_repository.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';
import 'package:motionfit/features/steps/data/steps_repository.dart';
import 'package:motionfit/features/workouts/data/workout_repository.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late File dbFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('motionfit_room_v3_');
    final source = File('test/fixtures/room_v3_fitness_tracker.db');
    expect(source.existsSync(), isTrue);
    dbFile = File(p.join(tempDir.path, 'fitness_tracker.db'));
    await source.copy(dbFile.path);
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  MotionfitDatabase open() =>
      MotionfitDatabase(NativeDatabase(dbFile, logStatements: false));

  test('opens Room v3 database with every existing row intact', () async {
    final db = open();
    addTearDown(db.close);

    final stepsDao = db.dailyStepsDao;
    final sensorRow = await stepsDao.getByDate('2026-07-10');
    expect(sensorRow?.steps, 4321);
    expect(sensorRow?.source, 'sensor');
    expect(sensorRow?.lastRawSensor, 123456);

    final manualRow = await stepsDao.getByDate('2026-07-11');
    expect(manualRow?.steps, 2500);
    expect(manualRow?.source, 'manual');
    expect(manualRow?.lastRawSensor, isNull);

    final workouts = await WorkoutRepository(db.workoutDao).getAll();
    expect(workouts, hasLength(2));
    expect(workouts.first.workoutType, 'Running');
    expect(workouts.first.workoutDate, '2026-07-11');
    expect(workouts.first.durationMinutes, 12);
    expect(workouts.first.durationSeconds, 700);
    expect(workouts.first.stepCount, 1500);
    expect(workouts.first.notes, isNull);
    expect(workouts.last.workoutType, 'Walking');
    expect(workouts.last.durationMinutes, 30);
    expect(workouts.last.durationSeconds, isNull);
    expect(workouts.last.stepCount, isNull);
    expect(workouts.last.notes, 'Morning walk');

    final goal = await GoalRepository(db.fitnessGoalDao).getGoal();
    expect(goal.dailyStepGoal, 9000);
    expect(goal.dailyWorkoutMinutesGoal, 45);

    final settings = await SettingsRepository(db.appSettingsDao).getSettings();
    expect(settings.isReminderEnabled, isTrue);
    expect(settings.reminderHour, 7);
    expect(settings.reminderMinute, 30);
    expect(settings.isAutoStepsEnabled, isTrue);
    expect(settings.isOnboardingCompleted, isTrue);

    expect(await db.runningSessionDao.get(), isNull);
  });

  test('schema version and Room identity hash are preserved', () async {
    final db = open();
    addTearDown(db.close);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);

    final master = await db
        .customSelect(
          'SELECT identity_hash FROM room_master_table WHERE id = 42',
        )
        .getSingle();
    expect(
      master.read<String>('identity_hash'),
      '7a04fc733095f299376a3ae782a034f5',
    );

    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
        )
        .get();
    final names = tables.map((row) => row.read<String>('name')).toList();
    expect(
      names,
      containsAll([
        'daily_steps',
        'workouts',
        'fitness_goals',
        'app_settings',
        'running_sessions',
        'room_master_table',
      ]),
    );
  });

  test('opening does not overwrite customized rows with defaults', () async {
    final db = open();
    addTearDown(db.close);
    final updates = await db.customSelect('SELECT changes() AS c').getSingle();
    expect(updates.read<int>('c'), 0);

    final goal = await db.fitnessGoalDao.get();
    expect(goal?.dailyStepGoal, 9000);
    final settings = await SettingsRepository(db.appSettingsDao).getSettings();
    expect(settings.isReminderEnabled, isTrue);
    expect(settings.reminderHour, 7);
  });

  test('writes through drift persist across reopen on upgraded file', () async {
    var db = open();
    final steps = StepsRepository(db, db.dailyStepsDao);
    final workouts = WorkoutRepository(db.workoutDao);

    expect((await steps.saveManualTotal('2026-07-11', 3100)).isSuccess, isTrue);
    expect(
      (await steps.applySensorReading('2026-07-10', 123500)).isSuccess,
      isTrue,
    );
    final insert = await workouts.insert(
      const Workout(
        workoutType: 'Yoga',
        workoutDate: '2026-07-12',
        durationMinutes: 20,
      ),
    );
    expect(insert.isSuccess, isTrue);
    await db.close();

    db = open();
    addTearDown(db.close);
    final manualRow = await db.dailyStepsDao.getByDate('2026-07-11');
    expect(manualRow?.steps, 3100);
    expect(manualRow?.source, 'manual');
    expect(manualRow?.lastRawSensor, isNull);

    final sensorRow = await db.dailyStepsDao.getByDate('2026-07-10');
    expect(sensorRow?.steps, 4365);
    expect(sensorRow?.lastRawSensor, 123500);

    final allWorkouts = await WorkoutRepository(db.workoutDao).getAll();
    expect(allWorkouts, hasLength(3));
    expect(allWorkouts.first.workoutType, 'Yoga');
    expect(allWorkouts.first.notes, isNull);
  });

  test('unique activity_date index still rejects duplicates', () async {
    final db = open();
    addTearDown(db.close);
    await expectLater(
      db.dailyStepsDao.insertIgnoringConflict(
        date: '2026-07-10',
        steps: 1,
        lastRawSensor: null,
        source: 'manual',
        createdAt: '2026-07-12T00:00:00',
        updatedAt: '2026-07-12T00:00:00',
      ),
      completion(0),
    );
    expect(await db.dailyStepsDao.getSteps('2026-07-10'), 4321);
  });
}
