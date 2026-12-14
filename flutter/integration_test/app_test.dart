import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/app.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/core/providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding, tabs, workout creation and run flow', (
    tester,
  ) async {
    final db = MotionfitDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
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
    expect(
      find.byKey(const ValueKey<String>('onboarding_skip')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey<String>('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('today_add_workout')),
      findsOneWidget,
    );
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
    final durationField = find.descendant(
      of: find.byKey(const ValueKey<String>('workout_edit_duration')),
      matching: find.byType(TextField),
    );
    await tester.enterText(durationField, '30');
    await tester.tap(find.byKey(const ValueKey<String>('workout_edit_save')));
    await tester.pumpAndSettle();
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

  testWidgets('native platform bridge answers core queries', (tester) async {
    const channel = MethodChannel('io.github.praneetx.motionfit/platform');
    final path = await channel.invokeMethod<String>('getDatabasePath');
    expect(path, isNotNull);
    expect(path, endsWith('fitness_tracker.db'));

    final status = await channel.invokeMethod<Map<Object?, Object?>>(
      'getTrackingStatus',
    );
    expect(status, isNotNull);
    expect(status!['mode'], isA<String>());
    expect(status['sensorAvailable'], isA<bool>());
    expect(status['notificationsAllowed'], isA<bool>());

    final notifications = await channel.invokeMethod<bool>(
      'notificationsEnabled',
    );
    expect(notifications, isA<bool>());
  });
}
