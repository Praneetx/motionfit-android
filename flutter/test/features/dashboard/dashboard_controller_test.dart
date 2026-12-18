import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/features/dashboard/presentation/dashboard_controller.dart';
import 'package:motionfit/features/settings/data/data_reset_repository.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';

import '../../support/test_database.dart';

void main() {
  const today = '2031-06-06';

  test('clearing all data gates the dashboard back to onboarding', () async {
    final db = await openTestDatabase();
    await SettingsRepository(db.appSettingsDao).setOnboardingCompleted(true);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final keepAlive = container.listen(dashboardControllerProvider, (_, _) {});
    addTearDown(keepAlive.close);
    final notifier = container.read(dashboardControllerProvider.notifier);

    await notifier.start(today);
    expect(container.read(dashboardControllerProvider).onboardingCompleted,
        isTrue);

    expect((await DataResetRepository(db).clearAllData()).isSuccess, isTrue);
    await notifier.load(today);

    final state = container.read(dashboardControllerProvider);
    expect(state.onboardingCompleted, isFalse);
    expect(state.data, isNull);
    expect(state.errorMessage, isNull);
  });
}
