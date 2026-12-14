import '../../../core/db/database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../domain/workout.dart';
import 'workout_dao.dart';

/// Read/write access to the `workouts` table.
class WorkoutRepository {
  WorkoutRepository(this._dao);

  final WorkoutDao _dao;

  static Workout _toModel(WorkoutRow row) {
    return Workout(
      workoutType: row.workoutType,
      workoutDate: row.workoutDate,
      durationMinutes: row.durationMinutes,
      notes: row.notes,
      id: row.id,
      durationSeconds: row.durationSeconds,
      stepCount: row.stepCount,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static String? _validate(Workout? workout) {
    if (workout == null) {
      return 'The workout details are missing.';
    }
    if (workout.workoutType == null || workout.workoutType!.trim().isEmpty) {
      return 'Please choose a workout type.';
    }
    if (!DateUtils.isValidIsoDate(workout.workoutDate)) {
      return 'Please choose a valid workout date.';
    }
    if (workout.durationMinutes <= 0) {
      return 'Duration must be a positive number of minutes.';
    }
    if (workout.durationSeconds != null && workout.durationSeconds! <= 0) {
      return 'Exact duration must be a positive number of seconds.';
    }
    if (workout.stepCount != null && workout.stepCount! < 0) {
      return 'Step count cannot be negative.';
    }
    return null;
  }

  static String? _cleanNotes(String? notes) {
    final trimmed = notes?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Inserts a new workout after validating its fields. Returns the new id via
  /// [onInserted] when provided.
  Future<OperationResult> insert(
    Workout? workout, {
    void Function(int id)? onInserted,
  }) async {
    final validationError = _validate(workout);
    if (validationError != null) {
      return OperationResult.error(validationError);
    }
    final valid = workout!;
    try {
      final now = DateUtils.nowTimestamp();
      final id = await _dao.insertWorkout(
        workoutType: valid.workoutType ?? '',
        workoutDate: valid.workoutDate ?? '',
        durationMinutes: valid.durationMinutes,
        durationSeconds: valid.durationSeconds,
        stepCount: valid.stepCount,
        notes: _cleanNotes(valid.notes),
        createdAt: now,
        updatedAt: now,
      );
      if (id <= 0) {
        return OperationResult.error(
          'Could not save the workout. Please try again.',
        );
      }
      onInserted?.call(id);
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not save the workout. Please try again.',
      );
    }
  }

  /// Updates an existing workout (matched by its id).
  Future<OperationResult> update(Workout? workout) async {
    if (workout == null || workout.id <= 0) {
      return OperationResult.error('This workout could not be found.');
    }
    final validationError = _validate(workout);
    if (validationError != null) {
      return OperationResult.error(validationError);
    }
    try {
      final rows = await _dao.updateWorkout(
        id: workout.id,
        workoutType: workout.workoutType!.trim(),
        workoutDate: workout.workoutDate!,
        durationMinutes: workout.durationMinutes,
        durationSeconds: workout.durationSeconds,
        stepCount: workout.stepCount,
        notes: _cleanNotes(workout.notes),
        updatedAt: DateUtils.nowTimestamp(),
      );
      if (rows == 0) {
        return OperationResult.error('This workout could not be found.');
      }
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not update the workout. Please try again.',
      );
    }
  }

  Future<OperationResult> delete(int workoutId) async {
    try {
      final rows = await _dao.deleteById(workoutId);
      if (rows == 0) {
        return OperationResult.error('This workout could not be found.');
      }
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not delete the workout. Please try again.',
      );
    }
  }

  Future<OperationResult> deleteAll() async {
    try {
      await _dao.deleteAll();
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error('Could not delete workout records.');
    }
  }

  Future<Workout?> getById(int workoutId) async {
    try {
      final row = await _dao.getById(workoutId);
      return row == null ? null : _toModel(row);
    } catch (_) {
      return null;
    }
  }

  /// Returns workouts newest first, optionally filtered.
  ///
  /// [typeFilter] blank/null = all types; [dateFilter] blank/null = all dates;
  /// [limit] 0 or less = no limit.
  Future<List<Workout>> getWorkouts(
    String? typeFilter,
    String? dateFilter,
    int limit,
  ) async {
    try {
      return await loadWorkouts(typeFilter, dateFilter, limit);
    } catch (_) {
      return const [];
    }
  }

  /// Strict, screen-facing variant for distinguishing a failed read from a
  /// real empty list.
  Future<LoadResult<List<Workout>>> loadWorkoutsResult(
    String? typeFilter,
    String? dateFilter,
    int limit,
  ) async {
    try {
      return LoadResult.success(
        await loadWorkouts(typeFilter, dateFilter, limit),
      );
    } catch (_) {
      return LoadResult.error(
        'Could not load workouts. Please try again.',
      );
    }
  }

  Future<List<Workout>> loadWorkouts(
    String? typeFilter,
    String? dateFilter,
    int limit,
  ) async {
    final type = typeFilter?.trim();
    final date = dateFilter?.trim();
    final rows = await _dao.query(
      type: (type == null || type.isEmpty) ? null : type,
      date: (date == null || date.isEmpty) ? null : date,
      limit: limit,
    );
    return rows.map(_toModel).toList();
  }

  Future<List<Workout>> getAll() => getWorkouts(null, null, 0);

  Future<List<Workout>> getForDate(String? dateIso) =>
      getWorkouts(null, dateIso, 0);

  Future<List<Workout>> getRecent(int limit) => getWorkouts(null, null, limit);
}
