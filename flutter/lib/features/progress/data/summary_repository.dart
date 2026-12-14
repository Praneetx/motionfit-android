import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../../steps/data/daily_steps_dao.dart';
import '../../workouts/data/workout_dao.dart';
import '../domain/activity_summary_calculator.dart';
import '../domain/day_activity.dart';
import '../domain/day_summary.dart';

/// Builds aggregated day/week/month activity data from the database.
///
/// SQL does the grouping per calendar day; [ActivitySummaryCalculator] then
/// fills in zero-activity days and calculates totals/averages.
class SummaryRepository {
  SummaryRepository(this._dailyStepsDao, this._workoutDao);

  final DailyStepsDao _dailyStepsDao;
  final WorkoutDao _workoutDao;

  /// Steps + workout totals for a single calendar day.
  Future<DaySummary> getDaySummary(String? dateIso) async {
    try {
      return await loadDaySummary(dateIso);
    } catch (_) {
      return DaySummary(
        dateIso: dateIso,
        steps: 0,
        workoutCount: 0,
        workoutMinutes: 0,
      );
    }
  }

  /// Strict variant for screens that must tell a failed read apart from a real
  /// zero.
  Future<DaySummary> loadDaySummary(String? dateIso) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return DaySummary(
        dateIso: dateIso,
        steps: 0,
        workoutCount: 0,
        workoutMinutes: 0,
      );
    }
    final date = dateIso!;
    final steps = await _dailyStepsDao.getSteps(date) ?? 0;
    final totals = await _workoutDao.totalsForDate(date);
    return DaySummary(
      dateIso: dateIso,
      steps: steps,
      workoutCount: totals?.workoutCount ?? 0,
      workoutMinutes: totals?.workoutMinutes ?? 0,
    );
  }

  /// Returns one [DayActivity] per calendar date from [start] to [end]
  /// inclusive. Days without activity are filled with zeros.
  Future<List<DayActivity>> getDailySeries(DateTime start, DateTime end) async {
    final dates = DateUtils.isoDatesBetween(start, end);
    if (dates.isEmpty) {
      return const [];
    }
    try {
      return ActivitySummaryCalculator.zeroFill(
        dates,
        await loadRecorded(start, end),
      );
    } catch (_) {
      return ActivitySummaryCalculator.zeroFill(dates, const []);
    }
  }

  /// Strict variant for screens that must distinguish a failed read from a
  /// real empty period. A successful empty period is still zero-filled.
  Future<LoadResult<List<DayActivity>>> loadDailySeriesResult(
    DateTime start,
    DateTime end,
  ) async {
    final dates = DateUtils.isoDatesBetween(start, end);
    if (dates.isEmpty) {
      return LoadResult.success(const <DayActivity>[]);
    }
    try {
      return LoadResult.success(
        ActivitySummaryCalculator.zeroFill(
          dates,
          await loadRecorded(start, end),
        ),
      );
    } catch (_) {
      return LoadResult.error(
        'Could not load progress data. Please try again.',
      );
    }
  }

  /// Aggregated series for the week containing [anyDayInWeek].
  Future<List<DayActivity>> getWeekSeries(DateTime anyDayInWeek) =>
      getDailySeries(
        DateUtils.startOfWeek(anyDayInWeek),
        DateUtils.endOfWeek(anyDayInWeek),
      );

  /// Aggregated series for the month containing [anyDayInMonth].
  Future<List<DayActivity>> getMonthSeries(DateTime anyDayInMonth) =>
      getDailySeries(
        DateUtils.startOfMonth(anyDayInMonth),
        DateUtils.endOfMonth(anyDayInMonth),
      );

  /// Loads the per-day rows that actually exist inside the range.
  Future<List<DayActivity>> loadRecorded(DateTime start, DateTime end) async {
    final startIso = DateUtils.formatIso(start);
    final endIso = DateUtils.formatIso(end);
    // Each slot is [steps, workoutMinutes, workoutCount].
    final perDay = <String, List<int>>{};

    for (final row in await _dailyStepsDao.getStepsInRange(startIso, endIso)) {
      final slot = perDay.putIfAbsent(row.date, () => [0, 0, 0]);
      slot[0] = row.steps;
    }
    for (final row in await _workoutDao.totalsInRange(startIso, endIso)) {
      final slot = perDay.putIfAbsent(row.date, () => [0, 0, 0]);
      slot[2] = row.workoutCount;
      slot[1] = row.workoutMinutes;
    }

    return [
      for (final entry in perDay.entries)
        DayActivity(
          dateIso: entry.key,
          steps: entry.value[0],
          workoutMinutes: entry.value[1],
          workoutCount: entry.value[2],
        ),
    ];
  }
}
