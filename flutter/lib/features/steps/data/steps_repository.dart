import '../../../core/db/database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../domain/daily_steps.dart';
import '../domain/step_count_engine.dart';
import 'daily_steps_dao.dart';

/// Read/write access to the `daily_steps` table.
///
/// One consolidated total per calendar day plus, for automatic tracking, the
/// latest raw `TYPE_STEP_COUNTER` checkpoint. Sensor writes are conditional on
/// the checkpoint that was read; if another writer changed it, the row is
/// reloaded and the reading is recomputed instead of overwriting a correction.
class StepsRepository {
  StepsRepository(this._database, this._dao);

  final MotionfitDatabase _database;
  final DailyStepsDao _dao;

  static const int _maxConflictAttempts = 5;

  static DailySteps _toModel(DailyStepsRow row) {
    return DailySteps(
      activityDate: row.activityDate,
      steps: row.steps,
      source: row.source,
      id: row.id,
      lastRawSensor: row.lastRawSensor,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static StepDayState? _toStepDayState(DailySteps? row) {
    if (row == null) {
      return null;
    }
    return StepDayState(
      row.activityDate ?? '',
      row.steps,
      row.lastRawSensor,
      StepSource.fromWireValue(row.source),
    );
  }

  /// Creates or updates the consolidated step total for one date.
  ///
  /// Always clears the sensor checkpoint so a typed total cannot be undone by
  /// the next sensor reading.
  Future<OperationResult> saveDailySteps(
    String? dateIso,
    int steps,
    String? source,
  ) async {
    if (steps < 0) {
      return OperationResult.error('Step total cannot be negative.');
    }
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    final safeSource = (source == null || source.trim().isEmpty)
        ? DailySteps.sourceManual
        : source.trim();
    final date = dateIso!;

    try {
      await _database.transaction(() async {
        final now = DateUtils.nowTimestamp();
        final updated = await _dao.updateManualTotal(
          date: date,
          steps: steps,
          source: safeSource,
          updatedAt: now,
        );
        if (updated == 0) {
          final insertNow = DateUtils.nowTimestamp();
          await _dao.insertIgnoringConflict(
            date: date,
            steps: steps,
            lastRawSensor: null,
            source: safeSource,
            createdAt: insertNow,
            updatedAt: insertNow,
          );
        }
      });
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not save the step total. Please try again.',
      );
    }
  }

  /// Saves an absolute manual total with automatic tracking off.
  Future<OperationResult> saveManualTotal(String? dateIso, int total) =>
      saveDailySteps(dateIso, total, DailySteps.sourceManual);

  /// Applies one raw `TYPE_STEP_COUNTER` reading to a date.
  Future<OperationResult> applySensorReading(String? dateIso, int raw) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    return _applySensorReadingFrom(
      dateIso,
      raw,
      await _getForDate(dateIso),
    );
  }

  /// Applies a reading from an already-loaded row snapshot. A stale snapshot is
  /// detected by the conditional write, reloaded and recomputed.
  Future<OperationResult> applySensorReadingFrom(
    String? dateIso,
    int raw,
    DailySteps? loaded,
  ) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    return _applySensorReadingFrom(dateIso, raw, loaded);
  }

  Future<OperationResult> _applySensorReadingFrom(
    String? dateIso,
    int raw,
    DailySteps? loaded,
  ) async {
    final date = dateIso!;
    try {
      var current = loaded;
      for (var attempt = 0; attempt < _maxConflictAttempts; attempt++) {
        final update = StepCountEngine.applyReading(
          _toStepDayState(current),
          raw,
          date,
        );
        if (!update.writeRequired) {
          return OperationResult.ok();
        }

        final rows = await _writeSensorUpdate(date, current, update);
        if (rows > 0) {
          return OperationResult.ok();
        }

        current = await _readForDate(date);
      }
      return OperationResult.error(
        'The step record changed while saving. Please try again.',
      );
    } catch (_) {
      return OperationResult.error(
        'Could not apply the step reading. Please try again.',
      );
    }
  }

  /// Applies a reading across a midnight boundary observed continuously by the
  /// same service. Only the gap since the previous day's checkpoint is credited
  /// to the new day; the previous day's row is never modified.
  Future<OperationResult> applyContinuousSensorReading(
    String? dateIso,
    int raw,
    String? previousDateIso,
    int? previousCheckpoint,
  ) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    final date = dateIso!;
    if (previousDateIso == null ||
        previousCheckpoint == null ||
        !DateUtils.isValidIsoDate(previousDateIso) ||
        previousDateIso.compareTo(date) >= 0) {
      return applySensorReading(date, raw);
    }
    try {
      final current = await _readForDate(date);
      if (current != null) {
        return await _applySensorReadingFrom(date, raw, current);
      }

      final previous = StepDayState(
        previousDateIso,
        0,
        previousCheckpoint,
        StepSource.sensor,
      );
      final update = StepCountEngine.applyReading(
        previous,
        raw,
        date,
        carryPreviousCheckpoint: true,
      );
      final rows = await _writeSensorUpdate(date, null, update);
      if (rows > 0) {
        return OperationResult.ok();
      }
      return await applySensorReading(date, raw);
    } catch (_) {
      return OperationResult.error(
        'Could not apply the step reading. Please try again.',
      );
    }
  }

  /// Sets an absolute user total. When [rawNow] is available it becomes the new
  /// checkpoint and the source becomes `sensor_adjusted`; when it is `null` the
  /// checkpoint is cleared and the source is `manual`.
  Future<OperationResult> calibrate(
    String? dateIso,
    int total,
    int? rawNow,
  ) async {
    if (total < 0) {
      return OperationResult.error('Step total cannot be negative.');
    }
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    return await _calibrateFrom(
      dateIso,
      total,
      rawNow,
      await _getForDate(dateIso),
    );
  }

  /// Applies a calibration from an already-loaded row snapshot.
  Future<OperationResult> calibrateFrom(
    String? dateIso,
    int total,
    int? rawNow,
    DailySteps? loaded,
  ) async {
    if (total < 0) {
      return OperationResult.error('Step total cannot be negative.');
    }
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return OperationResult.error('The selected date is not valid.');
    }
    return _calibrateFrom(dateIso, total, rawNow, loaded);
  }

  Future<OperationResult> _calibrateFrom(
    String? dateIso,
    int total,
    int? rawNow,
    DailySteps? loaded,
  ) async {
    final date = dateIso!;
    try {
      var current = loaded;
      for (var attempt = 0; attempt < _maxConflictAttempts; attempt++) {
        final update = StepCountEngine.calibrate(
          _toStepDayState(current),
          total,
          rawNow,
          date,
        );
        final rows = await _writeCalibrationUpdate(date, current, update);
        if (rows > 0) {
          return OperationResult.ok();
        }
        current = await _readForDate(date);
      }
      return OperationResult.error(
        'The step record changed while saving. Please try again.',
      );
    } catch (_) {
      return OperationResult.error(
        'Could not save the step total. Please try again.',
      );
    }
  }

  /// Returns the step row for a date, or `null` when nothing is recorded.
  Future<DailySteps?> getForDate(String? dateIso) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return null;
    }
    return _getForDate(dateIso);
  }

  Future<DailySteps?> _getForDate(String? dateIso) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return null;
    }
    try {
      return await _readForDate(dateIso!);
    } catch (_) {
      return null;
    }
  }

  Future<DailySteps?> _readForDate(String dateIso) async {
    final row = await _dao.getByDate(dateIso);
    return row == null ? null : _toModel(row);
  }

  /// All step records, newest calendar date first.
  Future<List<DailySteps>> getAll() async {
    try {
      final rows = await _dao.getAll();
      return rows.map(_toModel).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Deletes every step record (used by "clear all data").
  Future<OperationResult> deleteAll() async {
    try {
      await _dao.deleteAll();
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error('Could not delete step records.');
    }
  }

  Future<int> _writeSensorUpdate(
    String dateIso,
    DailySteps? current,
    StepUpdate update,
  ) {
    return _database.transaction(() async {
      if (current == null) {
        return _insertState(dateIso, update);
      }
      if (update.writeMode == StepWriteMode.absolute) {
        return _updateAbsolute(dateIso, update);
      }
      return _updateDelta(dateIso, update);
    });
  }

  Future<int> _writeCalibrationUpdate(
    String dateIso,
    DailySteps? current,
    StepUpdate update,
  ) {
    return _database.transaction(() async {
      if (current == null) {
        return _insertState(dateIso, update);
      }
      return _updateAbsolute(dateIso, update);
    });
  }

  Future<int> _insertState(String dateIso, StepUpdate update) {
    final state = update.state;
    final now = DateUtils.nowTimestamp();
    return _dao.insertIgnoringConflict(
      date: dateIso,
      steps: state.steps < 0 ? 0 : state.steps,
      lastRawSensor: state.lastRawSensor,
      source: state.source.wireValue,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<int> _updateDelta(String dateIso, StepUpdate update) {
    final state = update.state;
    return _dao.updateDelta(
      date: dateIso,
      stepsDelta: update.stepsDelta < 0 ? 0 : update.stepsDelta,
      lastRawSensor: state.lastRawSensor,
      source: state.source.wireValue,
      updatedAt: DateUtils.nowTimestamp(),
      expectedLastRawSensor: update.expectedLastRawSensor,
    );
  }

  Future<int> _updateAbsolute(String dateIso, StepUpdate update) {
    final state = update.state;
    return _dao.updateAbsolute(
      date: dateIso,
      steps: state.steps < 0 ? 0 : state.steps,
      lastRawSensor: state.lastRawSensor,
      source: state.source.wireValue,
      updatedAt: DateUtils.nowTimestamp(),
      expectedLastRawSensor: update.expectedLastRawSensor,
    );
  }
}
