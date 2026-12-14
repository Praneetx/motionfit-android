import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/features/steps/data/steps_repository.dart';
import 'package:motionfit/features/steps/domain/daily_steps.dart';

import '../../support/test_database.dart';

void main() {
  const date = '2031-06-10';
  const otherDate = '2031-06-11';

  late StepsRepository repository;
  late MotionfitDatabase db;

  setUp(() async {
    db = await openTestDatabase();
    repository = StepsRepository(db, db.dailyStepsDao);
  });

  Future<void> assertStored(
    int expectedSteps,
    int? expectedCheckpoint,
    String expectedSource,
  ) async {
    final stored = await repository.getForDate(date);
    expect(stored, isNotNull);
    expect(stored!.steps, expectedSteps);
    expect(stored.lastRawSensor, expectedCheckpoint);
    expect(stored.source, expectedSource);
  }

  Future<void> setStoredState(int steps, int? checkpoint, String source) async {
    final updated = await db.customUpdate(
      'UPDATE daily_steps SET steps = ?, last_raw_sensor = ?, source = ? '
      'WHERE activity_date = ?',
      variables: [
        Variable<int>(steps),
        Variable<int>(checkpoint),
        Variable<String>(source),
        Variable<String>(date),
      ],
      updates: {db.dailyStepsTable},
    );
    expect(updated, 1);
  }

  test(
    'first sensor reading starts at zero with checkpoint and sensor source',
    () async {
      expect(
        (await repository.applySensorReading(date, 1000)).isSuccess,
        isTrue,
      );

      await assertStored(0, 1000, DailySteps.sourceSensor);
    },
  );

  test('later sensor reading adds exactly the delta', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1010)).isSuccess, isTrue);

    await assertStored(10, 1010, DailySteps.sourceSensor);
  });

  test('duplicate reading changes nothing', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1010)).isSuccess, isTrue);

    await db.customStatement(
      'UPDATE daily_steps SET updated_at = ? WHERE activity_date = ?',
      ['2000-01-01T00:00:00', date],
    );

    final before = await repository.getForDate(date);
    expect((await repository.applySensorReading(date, 1010)).isSuccess, isTrue);
    final after = await repository.getForDate(date);

    expect(before, isNotNull);
    expect(after, isNotNull);
    expect(after!.steps, before!.steps);
    expect(after.lastRawSensor, before.lastRawSensor);
    expect(after.source, before.source);
    expect(after.updatedAt, before.updatedAt);
  });

  test('decreasing reading preserves total and moves checkpoint', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1010)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 900)).isSuccess, isTrue);

    await assertStored(10, 900, DailySteps.sourceSensor);
  });

  test('calibration sets absolute total checkpoint and future delta', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1100)).isSuccess, isTrue);
    await assertStored(100, 1100, DailySteps.sourceSensor);

    expect((await repository.calibrate(date, 5000, 1100)).isSuccess, isTrue);
    await assertStored(5000, 1100, DailySteps.sourceSensorAdjusted);

    expect((await repository.applySensorReading(date, 1110)).isSuccess, isTrue);
    await assertStored(5010, 1110, DailySteps.sourceSensorAdjusted);
  });

  test(
    'manual total with auto off clears checkpoint and uses manual source',
    () async {
      expect(
        (await repository.applySensorReading(date, 1000)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.applySensorReading(date, 1100)).isSuccess,
        isTrue,
      );
      await assertStored(100, 1100, DailySteps.sourceSensor);

      expect((await repository.saveManualTotal(date, 7000)).isSuccess, isTrue);
      await assertStored(7000, null, DailySteps.sourceManual);

      expect(
        (await repository.applySensorReading(date, 2000)).isSuccess,
        isTrue,
      );
      await assertStored(7000, 2000, DailySteps.sourceSensorAdjusted);
      expect(
        (await repository.applySensorReading(date, 2010)).isSuccess,
        isTrue,
      );
      await assertStored(7010, 2010, DailySteps.sourceSensorAdjusted);
    },
  );

  test('existing save method also clears checkpoint', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1100)).isSuccess, isTrue);

    expect(
      (await repository.saveDailySteps(
        date,
        8000,
        DailySteps.sourceManual,
      )).isSuccess,
      isTrue,
    );
    await assertStored(8000, null, DailySteps.sourceManual);
  });

  test(
    'manual calibration without raw preserves total until next reading',
    () async {
      expect(
        (await repository.applySensorReading(date, 1000)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.applySensorReading(date, 1100)).isSuccess,
        isTrue,
      );

      expect((await repository.calibrate(date, 6000, null)).isSuccess, isTrue);
      await assertStored(6000, null, DailySteps.sourceManual);

      expect(
        (await repository.applySensorReading(date, 5000)).isSuccess,
        isTrue,
      );
      await assertStored(6000, 5000, DailySteps.sourceSensorAdjusted);
      expect(
        (await repository.applySensorReading(date, 5010)).isSuccess,
        isTrue,
      );
      await assertStored(6010, 5010, DailySteps.sourceSensorAdjusted);
    },
  );

  test('stale checkpoint is detected reloaded and never overwritten', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    final stale = await repository.getForDate(date);
    expect(stale, isNotNull);
    expect(stale!.lastRawSensor, 1000);

    await setStoredState(500, 2000, DailySteps.sourceSensorAdjusted);

    expect(
      (await repository.applySensorReadingFrom(date, 2010, stale)).isSuccess,
      isTrue,
    );

    await assertStored(510, 2010, DailySteps.sourceSensorAdjusted);
  });

  test('repeated saves keep one row per date', () async {
    expect((await repository.applySensorReading(date, 1000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 1010)).isSuccess, isTrue);
    expect((await repository.saveManualTotal(date, 2000)).isSuccess, isTrue);
    expect((await repository.applySensorReading(date, 3000)).isSuccess, isTrue);
    expect(
      (await repository.applySensorReading(otherDate, 3100)).isSuccess,
      isTrue,
    );

    final rows = await db
        .customSelect(
          'SELECT COUNT(*) AS c FROM daily_steps WHERE activity_date = ?',
          variables: [Variable<String>(date)],
        )
        .getSingle();
    expect(rows.read<int>('c'), 1);
    expect((await repository.getAll()), hasLength(2));
  });

  test(
    'continuous midnight reading carries the gap into the new day',
    () async {
      expect(
        (await repository.applySensorReading(date, 1000)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.applySensorReading(date, 1010)).isSuccess,
        isTrue,
      );

      expect(
        (await repository.applyContinuousSensorReading(
          otherDate,
          1100,
          date,
          1010,
        )).isSuccess,
        isTrue,
      );

      final previous = await repository.getForDate(date);
      final next = await repository.getForDate(otherDate);
      expect(previous, isNotNull);
      expect(next, isNotNull);
      expect(previous!.steps, 10);
      expect(previous.lastRawSensor, 1010);
      expect(next!.steps, 90);
      expect(next.lastRawSensor, 1100);
      expect(next.source, DailySteps.sourceSensor);
    },
  );

  test(
    'continuous midnight reading preserves existing manual new day total',
    () async {
      expect(
        (await repository.saveManualTotal(otherDate, 5000)).isSuccess,
        isTrue,
      );

      expect(
        (await repository.applyContinuousSensorReading(
          otherDate,
          1100,
          date,
          1010,
        )).isSuccess,
        isTrue,
      );

      final next = await repository.getForDate(otherDate);
      expect(next, isNotNull);
      expect(next!.steps, 5000);
      expect(next.lastRawSensor, 1100);
      expect(next.source, DailySteps.sourceSensorAdjusted);
    },
  );

  test('negative manual total is rejected without writing', () async {
    final result = await repository.saveManualTotal(date, -1);

    expect(result.isSuccess, isFalse);
    expect(await repository.getForDate(date), isNull);
  });

  test('invalid date and negative calibration are rejected', () async {
    expect(
      (await repository.saveManualTotal('not-a-date', 10)).isSuccess,
      isFalse,
    );
    expect((await repository.calibrate(date, -1, 10)).isSuccess, isFalse);
    expect(
      (await repository.applySensorReading('2026-02-30', 10)).isSuccess,
      isFalse,
    );
    expect(await repository.getForDate(date), isNull);
  });
}
