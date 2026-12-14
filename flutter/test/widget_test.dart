import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/app.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/strings.dart';

import 'support/test_database.dart';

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
