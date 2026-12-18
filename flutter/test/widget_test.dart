import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/app.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/strings.dart';
import 'package:motionfit/core/utils/date_utils.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';
import 'package:motionfit/features/steps/data/steps_repository.dart';
import 'package:motionfit/platform/local_platform_services.dart';
import 'package:motionfit/platform/platform_services.dart';

import 'support/test_database.dart';

class _LaunchablePlatformServices extends LocalPlatformServices {
  _LaunchablePlatformServices({
    required super.settingsRepository,
    required super.stepsRepository,
  });

  final StreamController<LaunchRequest> _launches =
      StreamController<LaunchRequest>.broadcast();

  @override
  Stream<LaunchRequest> get launchRequests => _launches.stream;

  void emit(LaunchRequest request) => _launches.add(request);

  Future<void> close() => _launches.close();
}

void main() {
  testWidgets('app boots to onboarding on a fresh database', (tester) async {
    final db = await openTestDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MotionfitApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingWelcomeTitle), findsOneWidget);
    expect(find.text(AppStrings.onboardingPrivacyTitle), findsOneWidget);
  });

  testWidgets('today heading follows the selected day', (tester) async {
    final db = await openTestDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MotionfitApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_skip')));
    await tester.pumpAndSettle();
    String heading() => tester
        .widget<Text>(find.byKey(const ValueKey<String>('today_title')))
        .data!;
    expect(heading(), AppStrings.titleToday);

    final previous = find.byIcon(Icons.chevron_left_rounded).first;
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(heading(), AppStrings.titleYesterday);

    final twoDaysAgo = DateUtils.weekdayLong(
      DateUtils.formatIso(DateTime.now().subtract(const Duration(days: 2))),
    );
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(heading(), twoDaysAgo);

    final next = find.byIcon(Icons.chevron_right_rounded).first;
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(heading(), AppStrings.titleToday);
  });

  testWidgets('launch requests route to the requested destination', (
    tester,
  ) async {
    final db = await openTestDatabase();
    final platform = _LaunchablePlatformServices(
      settingsRepository: SettingsRepository(db.appSettingsDao),
      stepsRepository: StepsRepository(db, db.dailyStepsDao),
    );
    addTearDown(platform.close);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        platformServicesProvider.overrideWithValue(platform),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotionfitApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_skip')));
    await tester.pumpAndSettle();

    platform.emit(const LaunchRequest(target: LaunchTarget.workouts));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('workouts_title')),
      findsOneWidget,
    );

    platform.emit(const LaunchRequest(target: LaunchTarget.progress));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('progress_empty_card')),
      findsOneWidget,
    );

    platform.emit(
      const LaunchRequest(target: LaunchTarget.workout, workoutId: null),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('workouts_title')),
      findsOneWidget,
    );
  });

  _navigationAndWorkoutFlow();
}

void _navigationAndWorkoutFlow() {
  testWidgets('skip unlocks tabs, navigation, and adding a workout', (
    tester,
  ) async {
    final db = await openTestDatabase();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MotionfitApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('nav_workouts')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('nav_workouts')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('workouts_title')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav_progress')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('progress_empty_card')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav_settings')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('settings_title')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav_today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('today_add_workout')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('workout_edit_save')),
      findsOneWidget,
    );

    final durationField = find.descendant(
      of: find.byKey(const ValueKey<String>('workout_edit_duration')),
      matching: find.byType(TextField),
    );
    await tester.enterText(durationField, '30');
    await tester.tap(find.byKey(const ValueKey<String>('workout_edit_save')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );
    expect(find.text('Walking'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('nav_run')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('running_start')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('running_close')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
  });
}
