import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/features/settings/presentation/settings_screen.dart';

import '../../support/test_database.dart';

Future<void> pumpSettings(
  WidgetTester tester, {
  required TargetPlatform platform,
}) async {
  final db = await openTestDatabase();
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: motionfitTheme().copyWith(platform: platform),
        home: SettingsScreen(onEditGoals: () {}, onSelectTab: (_) {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('battery settings action is shown on Android', (tester) async {
    await pumpSettings(tester, platform: TargetPlatform.android);
    expect(
      find.byKey(const ValueKey<String>('settings_battery')),
      findsOneWidget,
    );
  });

  testWidgets('battery settings action is hidden on iOS', (tester) async {
    await pumpSettings(tester, platform: TargetPlatform.iOS);
    expect(
      find.byKey(const ValueKey<String>('settings_battery')),
      findsNothing,
    );
  });
}
