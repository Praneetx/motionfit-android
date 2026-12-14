import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';

part 'daily_steps_dao.g.dart';

class StepDayRow {
  const StepDayRow({required this.date, required this.steps});

  final String date;
  final int steps;
}

@DriftAccessor(tables: [DailyStepsTable])
class DailyStepsDao extends DatabaseAccessor<MotionfitDatabase>
    with _$DailyStepsDaoMixin {
  DailyStepsDao(super.attachedDatabase);

  static DailyStepsRow _map(QueryRow row) {
    return DailyStepsRow(
      id: row.read<int>('id'),
      activityDate: row.read<String>('activity_date'),
      steps: row.read<int>('steps'),
      source: row.read<String>('source'),
      lastRawSensor: row.readNullable<int>('last_raw_sensor'),
      createdAt: row.read<String>('created_at'),
      updatedAt: row.read<String>('updated_at'),
    );
  }

  Future<DailyStepsRow?> getByDate(String date) async {
    final row = await customSelect(
      'SELECT * FROM daily_steps WHERE activity_date = ? LIMIT 1',
      variables: [Variable<String>(date)],
      readsFrom: {dailyStepsTable},
    ).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<List<DailyStepsRow>> getAll() async {
    final rows = await customSelect(
      'SELECT * FROM daily_steps ORDER BY activity_date DESC',
      readsFrom: {dailyStepsTable},
    ).get();
    return rows.map(_map).toList();
  }

  Future<int?> getSteps(String date) async {
    final row = await customSelect(
      'SELECT steps FROM daily_steps WHERE activity_date = ? LIMIT 1',
      variables: [Variable<String>(date)],
      readsFrom: {dailyStepsTable},
    ).getSingleOrNull();
    return row?.read<int>('steps');
  }

  Future<List<StepDayRow>> getStepsInRange(String start, String end) async {
    final rows = await customSelect(
      'SELECT activity_date AS date, steps AS steps FROM daily_steps '
      'WHERE activity_date BETWEEN ? AND ?',
      variables: [Variable<String>(start), Variable<String>(end)],
      readsFrom: {dailyStepsTable},
    ).get();
    return rows
        .map(
          (row) => StepDayRow(
            date: row.read<String>('date'),
            steps: row.read<int>('steps'),
          ),
        )
        .toList();
  }

  Stream<List<DailyStepsRow>> watchAll() {
    return customSelect(
      'SELECT * FROM daily_steps ORDER BY activity_date DESC',
      readsFrom: {dailyStepsTable},
    ).watch().map((rows) => rows.map(_map).toList());
  }

  Stream<DailyStepsRow?> watchByDate(String date) {
    return customSelect(
      'SELECT * FROM daily_steps WHERE activity_date = ? LIMIT 1',
      variables: [Variable<String>(date)],
      readsFrom: {dailyStepsTable},
    ).watch().map((rows) => rows.isEmpty ? null : _map(rows.first));
  }

  Stream<List<StepDayRow>> watchStepsInRange(String start, String end) {
    return customSelect(
      'SELECT activity_date AS date, steps AS steps FROM daily_steps '
      'WHERE activity_date BETWEEN ? AND ?',
      variables: [Variable<String>(start), Variable<String>(end)],
      readsFrom: {dailyStepsTable},
    ).watch().map(
      (rows) => rows
          .map(
            (row) => StepDayRow(
              date: row.read<String>('date'),
              steps: row.read<int>('steps'),
            ),
          )
          .toList(),
    );
  }

  /// Creates the row when absent; returns 1 when inserted, 0 on conflict.
  Future<int> insertIgnoringConflict({
    required String date,
    required int steps,
    required int? lastRawSensor,
    required String source,
    required String createdAt,
    required String updatedAt,
  }) {
    return customUpdate(
      'INSERT OR IGNORE INTO daily_steps '
      '(steps, last_raw_sensor, source, activity_date, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable<int>(steps),
        Variable<int>(lastRawSensor),
        Variable<String>(source),
        Variable<String>(date),
        Variable<String>(createdAt),
        Variable<String>(updatedAt),
      ],
      updates: {dailyStepsTable},
    );
  }

  Future<int> updateManualTotal({
    required String date,
    required int steps,
    required String source,
    required String updatedAt,
  }) {
    return customUpdate(
      'UPDATE daily_steps SET steps = ?, source = ?, '
      'last_raw_sensor = NULL, updated_at = ? WHERE activity_date = ?',
      variables: [
        Variable<int>(steps),
        Variable<String>(source),
        Variable<String>(updatedAt),
        Variable<String>(date),
      ],
      updates: {dailyStepsTable},
    );
  }

  Future<int> updateDelta({
    required String date,
    required int stepsDelta,
    required int? lastRawSensor,
    required String source,
    required String updatedAt,
    required int? expectedLastRawSensor,
  }) {
    final expectedClause = expectedLastRawSensor == null
        ? 'IS NULL'
        : '= ?';
    final variables = <Variable<Object>>[
      Variable<int>(stepsDelta < 0 ? 0 : stepsDelta),
      Variable<int>(lastRawSensor),
      Variable<String>(source),
      Variable<String>(updatedAt),
      Variable<String>(date),
      if (expectedLastRawSensor != null)
        Variable<int>(expectedLastRawSensor),
    ];
    return customUpdate(
      'UPDATE daily_steps SET steps = steps + ?, last_raw_sensor = ?, '
      'source = ?, updated_at = ? '
      'WHERE activity_date = ? AND last_raw_sensor $expectedClause',
      variables: variables,
      updates: {dailyStepsTable},
    );
  }

  Future<int> updateAbsolute({
    required String date,
    required int steps,
    required int? lastRawSensor,
    required String source,
    required String updatedAt,
    required int? expectedLastRawSensor,
  }) {
    final expectedClause = expectedLastRawSensor == null
        ? 'IS NULL'
        : '= ?';
    final variables = <Variable<Object>>[
      Variable<int>(steps < 0 ? 0 : steps),
      Variable<int>(lastRawSensor),
      Variable<String>(source),
      Variable<String>(updatedAt),
      Variable<String>(date),
      if (expectedLastRawSensor != null)
        Variable<int>(expectedLastRawSensor),
    ];
    return customUpdate(
      'UPDATE daily_steps SET steps = ?, last_raw_sensor = ?, source = ?, '
      'updated_at = ? WHERE activity_date = ? '
      'AND last_raw_sensor $expectedClause',
      variables: variables,
      updates: {dailyStepsTable},
    );
  }

  Future<int> deleteAll() {
    return customUpdate(
      'DELETE FROM daily_steps',
      updates: {dailyStepsTable},
    );
  }
}
