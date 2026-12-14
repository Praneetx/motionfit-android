import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/dashboard/data/dashboard_repository.dart';
import '../features/goals/data/goal_repository.dart';
import '../features/progress/data/summary_repository.dart';
import '../features/running/data/running_session_repository.dart';
import '../features/settings/data/data_reset_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/steps/data/steps_repository.dart';
import '../features/workouts/data/workout_repository.dart';
import '../platform/local_platform_services.dart';
import '../platform/local_running_tracker.dart';
import '../platform/platform_services.dart';
import 'db/database.dart';
import 'db/database_connection.dart';

/// App-wide dependency graph. Feature controllers read from these providers;
/// tests override them with in-memory databases and fakes.
final databaseProvider = Provider<MotionfitDatabase>((Ref ref) {
  final database = MotionfitDatabase(openNativeConnection());
  ref.onDispose(database.close);
  return database;
});

final goalRepositoryProvider = Provider<GoalRepository>((Ref ref) {
  return GoalRepository(ref.watch(databaseProvider).fitnessGoalDao);
});

final workoutRepositoryProvider = Provider<WorkoutRepository>((Ref ref) {
  return WorkoutRepository(ref.watch(databaseProvider).workoutDao);
});

final stepsRepositoryProvider = Provider<StepsRepository>((Ref ref) {
  final database = ref.watch(databaseProvider);
  return StepsRepository(database, database.dailyStepsDao);
});

final summaryRepositoryProvider = Provider<SummaryRepository>((Ref ref) {
  final database = ref.watch(databaseProvider);
  return SummaryRepository(database.dailyStepsDao, database.workoutDao);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((Ref ref) {
  return SettingsRepository(ref.watch(databaseProvider).appSettingsDao);
});

final dataResetRepositoryProvider = Provider<DataResetRepository>((Ref ref) {
  return DataResetRepository(ref.watch(databaseProvider));
});

final runningSessionRepositoryProvider = Provider<RunningSessionRepository>((
  Ref ref,
) {
  return RunningSessionRepository(ref.watch(databaseProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((Ref ref) {
  return DashboardRepository(
    ref.watch(summaryRepositoryProvider),
    ref.watch(goalRepositoryProvider),
    ref.watch(workoutRepositoryProvider),
  );
});

final platformServicesProvider = Provider<PlatformServices>((Ref ref) {
  return LocalPlatformServices(
    settingsRepository: ref.watch(settingsRepositoryProvider),
    stepsRepository: ref.watch(stepsRepositoryProvider),
  );
});

final stepCounterSourceProvider = Provider<StepCounterSource>((Ref ref) {
  return LocalStepCounterSource();
});

final runningTrackerProvider = Provider<RunningTracker>((Ref ref) {
  final tracker = LocalRunningTracker(
    repository: ref.watch(runningSessionRepositoryProvider),
    stepSource: ref.watch(stepCounterSourceProvider),
  );
  ref.onDispose(tracker.dispose);
  return tracker;
});
