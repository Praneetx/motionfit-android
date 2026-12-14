import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';

part 'running_session_dao.g.dart';

@DriftAccessor(tables: [RunningSessionsTable])
class RunningSessionDao extends DatabaseAccessor<MotionfitDatabase>
    with _$RunningSessionDaoMixin {
  RunningSessionDao(super.attachedDatabase);

  static RunningSessionRow _map(QueryRow row) {
    return RunningSessionRow(
      id: row.read<int>('id'),
      status: row.read<String>('status'),
      startedAt: row.read<String>('started_at'),
      startedElapsedMs: row.read<int>('started_elapsed_ms'),
      accumulatedMs: row.read<int>('accumulated_ms'),
      durationMs: row.read<int>('duration_ms'),
      lastResumedElapsedMs: row.readNullable<int>('last_resumed_elapsed_ms'),
      stepCount: row.read<int>('step_count'),
      startRawSteps: row.readNullable<int>('start_raw_steps'),
      lastRawSteps: row.readNullable<int>('last_raw_steps'),
      bootCount: row.read<int>('boot_count'),
      interrupted: row.read<int>('interrupted') != 0,
      createdAt: row.read<String>('created_at'),
      updatedAt: row.read<String>('updated_at'),
    );
  }

  Future<RunningSessionRow?> get() async {
    final row = await customSelect(
      'SELECT * FROM running_sessions WHERE id = 1 LIMIT 1',
      readsFrom: {runningSessionsTable},
    ).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Stream<RunningSessionRow?> watch() {
    return customSelect(
      'SELECT * FROM running_sessions WHERE id = 1 LIMIT 1',
      readsFrom: {runningSessionsTable},
    ).watch().map((rows) => rows.isEmpty ? null : _map(rows.first));
  }

  Future<int> insertSession({
    required int id,
    required String status,
    required String startedAt,
    required int startedElapsedMs,
    required int accumulatedMs,
    required int durationMs,
    required int? lastResumedElapsedMs,
    required int stepCount,
    required int? startRawSteps,
    required int? lastRawSteps,
    required int bootCount,
    required bool interrupted,
    required String createdAt,
    required String updatedAt,
  }) {
    return customUpdate(
      'INSERT INTO running_sessions '
      '(id, status, started_at, started_elapsed_ms, accumulated_ms, '
      'duration_ms, last_resumed_elapsed_ms, step_count, start_raw_steps, '
      'last_raw_steps, boot_count, interrupted, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable<int>(id),
        Variable<String>(status),
        Variable<String>(startedAt),
        Variable<int>(startedElapsedMs),
        Variable<int>(accumulatedMs),
        Variable<int>(durationMs),
        Variable<int>(lastResumedElapsedMs),
        Variable<int>(stepCount),
        Variable<int>(startRawSteps),
        Variable<int>(lastRawSteps),
        Variable<int>(bootCount),
        Variable<int>(interrupted ? 1 : 0),
        Variable<String>(createdAt),
        Variable<String>(updatedAt),
      ],
      updates: {runningSessionsTable},
    );
  }

  /// Persists the clock columns and clears or sets the recovery flag.
  Future<int> updateClock({
    required int id,
    required String status,
    required int accumulatedMs,
    required int durationMs,
    required int? lastResumedElapsedMs,
    required bool markInterrupted,
    required String updatedAt,
  }) {
    return customUpdate(
      'UPDATE running_sessions SET status = ?, accumulated_ms = ?, '
      'duration_ms = ?, last_resumed_elapsed_ms = ?, interrupted = ?, '
      'updated_at = ? WHERE id = ?',
      variables: [
        Variable<String>(status),
        Variable<int>(accumulatedMs),
        Variable<int>(durationMs),
        Variable<int>(lastResumedElapsedMs),
        Variable<int>(markInterrupted ? 1 : 0),
        Variable<String>(updatedAt),
        Variable<int>(id),
      ],
      updates: {runningSessionsTable},
    );
  }

  Future<int> updateSnapshot({
    required int id,
    required int durationMs,
    required int stepCount,
    required int? lastRawSteps,
    required String updatedAt,
  }) {
    return customUpdate(
      'UPDATE running_sessions SET duration_ms = ?, step_count = ?, '
      'last_raw_steps = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable<int>(durationMs),
        Variable<int>(stepCount),
        Variable<int>(lastRawSteps),
        Variable<String>(updatedAt),
        Variable<int>(id),
      ],
      updates: {runningSessionsTable},
    );
  }

  Future<int> initializeStepBaseline({
    required int id,
    required int startRawSteps,
    required String updatedAt,
  }) {
    return customUpdate(
      'UPDATE running_sessions SET start_raw_steps = ?, last_raw_steps = ?, '
      'step_count = 0, updated_at = ? WHERE id = ?',
      variables: [
        Variable<int>(startRawSteps),
        Variable<int>(startRawSteps),
        Variable<String>(updatedAt),
        Variable<int>(id),
      ],
      updates: {runningSessionsTable},
    );
  }

  Future<int> deleteById(int id) {
    return customUpdate(
      'DELETE FROM running_sessions WHERE id = ?',
      variables: [Variable<int>(id)],
      updates: {runningSessionsTable},
    );
  }

  Future<int> deleteAll() {
    return customUpdate(
      'DELETE FROM running_sessions',
      updates: {runningSessionsTable},
    );
  }
}
