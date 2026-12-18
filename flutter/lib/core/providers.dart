import 'package:flutter/foundation.dart';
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
import '../platform/native_platform_services.dart';
import '../platform/native_running_tracker.dart';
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

/// Overridden in `main()` on Android/iOS so screens talk to the native bridge;
/// unit and widget tests keep the local fallback.
final nativePlatformEnabledProvider = Provider<bool>((Ref ref) => false);

final platformServicesProvider = Provider<PlatformServices>((Ref ref) {
  if (ref.watch(nativePlatformEnabledProvider)) {
    final services = NativePlatformServices(
      settingsRepository: ref.watch(settingsRepositoryProvider),
      stepsRepository: ref.watch(stepsRepositoryProvider),
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
    );
    ref.onDispose(services.dispose);
    return services;
  }
  return LocalPlatformServices(
    settingsRepository: ref.watch(settingsRepositoryProvider),
    stepsRepository: ref.watch(stepsRepositoryProvider),
  );
});

final stepCounterSourceProvider = Provider<StepCounterSource>((Ref ref) {
  return LocalStepCounterSource();
});

final runningTrackerProvider = Provider<RunningTracker>((Ref ref) {
  final repository = ref.watch(runningSessionRepositoryProvider);
  if (ref.watch(nativePlatformEnabledProvider)) {
    final platform = ref.watch(platformServicesProvider);
    if (platform is NativePlatformServices) {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return NativeRunningTracker(
          channel: platform.channel,
          snapshots: platform.runningSnapshots,
        );
      }
      final tracker = LocalRunningTracker(
        repository: repository,
        stepSource: PedometerStepSource(platform.channel),
        environmentSource: () async {
          final info = await platform.trackingStatus();
          return RunningEnvironment(
            sensorAvailable: info.sensorAvailable,
            activityPermissionGranted: info.activityPermissionGranted,
            notificationsAllowed: info.notificationsAllowed,
          );
        },
      );
      ref.onDispose(tracker.dispose);
      return tracker;
    }
  }
  final tracker = LocalRunningTracker(
    repository: repository,
    stepSource: ref.watch(stepCounterSourceProvider),
  );
  ref.onDispose(tracker.dispose);
  return tracker;
});
