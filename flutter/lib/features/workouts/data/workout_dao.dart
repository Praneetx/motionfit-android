import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';

part 'workout_dao.g.dart';

class WorkoutDayTotals {
  const WorkoutDayTotals({
    required this.date,
    required this.workoutCount,
    required this.workoutMinutes,
  });

  final String date;
  final int workoutCount;
  final int workoutMinutes;
}

@DriftAccessor(tables: [WorkoutsTable])
class WorkoutDao extends DatabaseAccessor<MotionfitDatabase>
    with _$WorkoutDaoMixin {
  WorkoutDao(super.attachedDatabase);

  static const String _querySql =
      'SELECT * FROM workouts '
      'WHERE (? IS NULL OR workout_type = ?) '
      'AND (? IS NULL OR workout_date = ?) '
      'ORDER BY workout_date DESC, id DESC '
      'LIMIT CASE WHEN ? > 0 THEN ? ELSE -1 END';

  static WorkoutRow _map(QueryRow row) {
    return WorkoutRow(
      id: row.read<int>('id'),
      workoutType: row.read<String>('workout_type'),
      workoutDate: row.read<String>('workout_date'),
      durationMinutes: row.read<int>('duration_minutes'),
      durationSeconds: row.readNullable<int>('duration_seconds'),
      stepCount: row.readNullable<int>('step_count'),
      notes: row.readNullable<String>('notes'),
      createdAt: row.read<String>('created_at'),
      updatedAt: row.read<String>('updated_at'),
    );
  }

  static WorkoutDayTotals _mapTotals(QueryRow row) {
    return WorkoutDayTotals(
      date: row.read<String>('date'),
      workoutCount: row.read<int>('workoutCount'),
      workoutMinutes: row.read<int>('workoutMinutes'),
    );
  }

  List<Variable<Object>> _queryVariables(String? type, String? date, int limit) {
    return [
      Variable<String>(type),
      Variable<String>(type),
      Variable<String>(date),
      Variable<String>(date),
      Variable<int>(limit),
      Variable<int>(limit),
    ];
  }

  /// Inserts a workout and returns its generated row id.
  Future<int> insertWorkout({
    required String workoutType,
    required String workoutDate,
    required int durationMinutes,
    required int? durationSeconds,
    required int? stepCount,
    required String? notes,
    required String createdAt,
    required String updatedAt,
  }) {
    return customInsert(
      'INSERT INTO workouts (workout_type, workout_date, duration_minutes, '
      'duration_seconds, step_count, notes, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable<String>(workoutType),
        Variable<String>(workoutDate),
        Variable<int>(durationMinutes),
        Variable<int>(durationSeconds),
        Variable<int>(stepCount),
        Variable<String>(notes),
        Variable<String>(createdAt),
        Variable<String>(updatedAt),
      ],
      updates: {workoutsTable},
    );
  }

  Future<int> updateWorkout({
    required int id,
    required String workoutType,
    required String workoutDate,
    required int durationMinutes,
    required int? durationSeconds,
    required int? stepCount,
    required String? notes,
    required String updatedAt,
  }) {
    return customUpdate(
      'UPDATE workouts SET workout_type = ?, workout_date = ?, '
      'duration_minutes = ?, duration_seconds = ?, step_count = ?, notes = ?, '
      'updated_at = ? WHERE id = ?',
      variables: [
        Variable<String>(workoutType),
        Variable<String>(workoutDate),
        Variable<int>(durationMinutes),
        Variable<int>(durationSeconds),
        Variable<int>(stepCount),
        Variable<String>(notes),
        Variable<String>(updatedAt),
        Variable<int>(id),
      ],
      updates: {workoutsTable},
    );
  }

  Future<int> deleteById(int id) {
    return customUpdate(
      'DELETE FROM workouts WHERE id = ?',
      variables: [Variable<int>(id)],
      updates: {workoutsTable},
    );
  }

  Future<int> deleteAll() {
    return customUpdate(
      'DELETE FROM workouts',
      updates: {workoutsTable},
    );
  }

  Future<WorkoutRow?> getById(int id) async {
    final row = await customSelect(
      'SELECT * FROM workouts WHERE id = ? LIMIT 1',
      variables: [Variable<int>(id)],
      readsFrom: {workoutsTable},
    ).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Stream<WorkoutRow?> watchById(int id) {
    return customSelect(
      'SELECT * FROM workouts WHERE id = ? LIMIT 1',
      variables: [Variable<int>(id)],
      readsFrom: {workoutsTable},
    ).watch().map((rows) => rows.isEmpty ? null : _map(rows.first));
  }

  Future<int> minutesForDate(String date) async {
    final row = await customSelect(
      'SELECT IFNULL(SUM(duration_minutes), 0) AS minutes FROM workouts '
      'WHERE workout_date = ?',
      variables: [Variable<String>(date)],
      readsFrom: {workoutsTable},
    ).getSingle();
    return row.read<int>('minutes');
  }

  Future<WorkoutDayTotals?> totalsForDate(String date) async {
    final row = await customSelect(
      'SELECT workout_date AS date, COUNT(*) AS workoutCount, '
      'IFNULL(SUM(duration_minutes), 0) AS workoutMinutes '
      'FROM workouts WHERE workout_date = ? GROUP BY workout_date',
      variables: [Variable<String>(date)],
      readsFrom: {workoutsTable},
    ).getSingleOrNull();
    return row == null ? null : _mapTotals(row);
  }

  Stream<WorkoutDayTotals?> watchTotalsForDate(String date) {
    return customSelect(
      'SELECT workout_date AS date, COUNT(*) AS workoutCount, '
      'IFNULL(SUM(duration_minutes), 0) AS workoutMinutes '
      'FROM workouts WHERE workout_date = ? GROUP BY workout_date',
      variables: [Variable<String>(date)],
      readsFrom: {workoutsTable},
    ).watch().map((rows) => rows.isEmpty ? null : _mapTotals(rows.first));
  }

  Future<List<WorkoutDayTotals>> totalsInRange(String start, String end) async {
    final rows = await customSelect(
      'SELECT workout_date AS date, COUNT(*) AS workoutCount, '
      'IFNULL(SUM(duration_minutes), 0) AS workoutMinutes '
      'FROM workouts WHERE workout_date BETWEEN ? AND ? '
      'GROUP BY workout_date',
      variables: [Variable<String>(start), Variable<String>(end)],
      readsFrom: {workoutsTable},
    ).get();
    return rows.map(_mapTotals).toList();
  }

  Stream<List<WorkoutDayTotals>> watchTotalsInRange(
    String start,
    String end,
  ) {
    return customSelect(
      'SELECT workout_date AS date, COUNT(*) AS workoutCount, '
      'IFNULL(SUM(duration_minutes), 0) AS workoutMinutes '
      'FROM workouts WHERE workout_date BETWEEN ? AND ? '
      'GROUP BY workout_date',
      variables: [Variable<String>(start), Variable<String>(end)],
      readsFrom: {workoutsTable},
    ).watch().map((rows) => rows.map(_mapTotals).toList());
  }

  Future<List<WorkoutRow>> query({
    String? type,
    String? date,
    int limit = 0,
  }) async {
    final rows = await customSelect(
      _querySql,
      variables: _queryVariables(type, date, limit),
      readsFrom: {workoutsTable},
    ).get();
    return rows.map(_map).toList();
  }

  Stream<List<WorkoutRow>> watchQuery({
    String? type,
    String? date,
    int limit = 0,
  }) {
    return customSelect(
      _querySql,
      variables: _queryVariables(type, date, limit),
      readsFrom: {workoutsTable},
    ).watch().map((rows) => rows.map(_map).toList());
  }
}
