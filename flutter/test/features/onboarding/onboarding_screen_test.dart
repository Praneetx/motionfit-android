import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/db_constants.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/strings.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:motionfit/platform/local_platform_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_database.dart';

void main() {
  testWidgets('finishing onboarding validates and saves goals and settings', (
    tester,
  ) async {
    final db = await openTestDatabase();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final platform =
        container.read(platformServicesProvider) as LocalPlatformServices;
    platform.sensorAvailable = true;
    var done = 0;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: OnboardingScreen(onDone: () => done++),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stepField = find.descendant(
      of: find.byKey(const ValueKey<String>('onboarding_step_input')),
      matching: find.byType(TextField),
    );
    final minutesField = find.descendant(
      of: find.byKey(const ValueKey<String>('onboarding_minutes_input')),
      matching: find.byType(TextField),
    );
    expect(
      tester.widget<TextField>(stepField).controller!.text,
      '${DatabaseContract.defaultStepGoal}',
    );

    await tester.enterText(stepField, '0');
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_finish')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.goalsInvalid), findsWidgets);
    expect(done, 0);

    await tester.enterText(stepField, '12000');
    await tester.enterText(minutesField, '45');
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('onboarding_auto_toggle')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding_auto_toggle')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_finish')));
    await tester.pumpAndSettle();

    expect(done, 1);
    final goal = await container.read(goalRepositoryProvider).getGoal();
    expect(goal.dailyStepGoal, 12000);
    expect(goal.dailyWorkoutMinutesGoal, 45);
    final settings = await container
        .read(settingsRepositoryProvider)
        .getSettings();
    expect(settings.isAutoStepsEnabled, isTrue);
    expect(settings.isOnboardingCompleted, isTrue);
    expect(platform.activityPermissionGranted, isTrue);
  });

  testWidgets('skipping onboarding only marks it completed', (tester) async {
    final db = await openTestDatabase();
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    var done = 0;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: OnboardingScreen(onDone: () => done++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(done, 1);
    final settings = await container
        .read(settingsRepositoryProvider)
        .getSettings();
    expect(settings.isOnboardingCompleted, isTrue);
    expect(settings.isAutoStepsEnabled, isFalse);
  });
}
