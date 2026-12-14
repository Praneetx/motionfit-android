import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;
import 'package:motionfit/app.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/utils/date_utils.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';

Future<MotionfitDatabase> _seededDatabase() async {
  final db = MotionfitDatabase(NativeDatabase.memory());
  await db.customSelect('SELECT 1').get();
  final now = DateUtils.nowTimestamp();
  final today = DateUtils.todayIso();
  final anchor = DateUtils.parseIsoDate(today);
  await SettingsRepository(db.appSettingsDao).setOnboardingCompleted(true);
  await db.transaction(() async {
    for (var offset = 0; offset < 365; offset++) {
      final date = DateUtils.formatIso(
        DateTime(anchor.year, anchor.month, anchor.day - offset),
      );
      await db.dailyStepsDao.insertIgnoringConflict(
        date: date,
        steps: 4000 + (offset * 137) % 9000,
        lastRawSensor: null,
        source: 'manual',
        createdAt: now,
        updatedAt: now,
      );
      for (var j = 0; j < 2; j++) {
        await db.workoutDao.insertWorkout(
          workoutType: Workout.types[(offset + j) % Workout.types.length],
          workoutDate: date,
          durationMinutes: 20 + (offset + j) % 50,
          durationSeconds: null,
          stepCount: null,
          notes: offset.isEven && j == 0 ? 'Seeded benchmark workout' : null,
          createdAt: now,
          updatedAt: now,
        );
      }
    }
  });
  return db;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('365-day profile loads and navigates across key screens', (
    tester,
  ) async {
    final db = await _seededDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await binding.watchPerformance(() async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MotionfitApp(),
        ),
      );
      await tester.pumpAndSettle();
    }, reportKey: 'startup_365_day_profile');
    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );

    await binding.watchPerformance(() async {
      await tester.tap(find.byKey(const ValueKey<String>('nav_workouts')));
      await tester.pumpAndSettle();
    }, reportKey: 'today_to_workouts');
    expect(
      find.byKey(const ValueKey<String>('workouts_title')),
      findsOneWidget,
    );

    await binding.watchPerformance(() async {
      await tester.tap(find.byKey(const ValueKey<String>('nav_progress')));
      await tester.pumpAndSettle();
    }, reportKey: 'workouts_to_progress');
    expect(
      find.byKey(const ValueKey<String>('progress_total_steps')),
      findsOneWidget,
    );

    await binding.watchPerformance(() async {
      await tester.tap(find.byKey(const ValueKey<String>('nav_today')));
      await tester.pumpAndSettle();
    }, reportKey: 'progress_to_today');
    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );

    await binding.watchPerformance(() async {
      await tester.tap(find.byKey(const ValueKey<String>('nav_run')));
      await tester.pumpAndSettle();
    }, reportKey: 'today_to_run');
    expect(find.byKey(const ValueKey<String>('running_start')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('running_close')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));

    debugPrint('PERFORMANCE_REPORT ${binding.reportData}');
  });
}
