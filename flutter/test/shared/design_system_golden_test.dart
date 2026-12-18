@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/core/theme/wise_colors.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/core/theme/wise_typography.dart';
import 'package:motionfit/features/steps/domain/daily_steps.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';
import 'package:motionfit/shared/gallery/design_system_gallery.dart';
import 'package:motionfit/shared/navigation/top_destination.dart';
import 'package:motionfit/shared/widgets/floating_nav_bar.dart';
import 'package:motionfit/shared/widgets/step_history_row.dart';
import 'package:motionfit/shared/widgets/step_ring.dart';
import 'package:motionfit/shared/widgets/wise_card.dart';
import 'package:motionfit/shared/widgets/wise_charts.dart';
import 'package:motionfit/shared/widgets/workout_row.dart';

Future<void> _loadInterFonts() async {
  final loader = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/inter_regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/inter_semibold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/inter_black.ttf'));
  await loader.load();
}

Future<void> _pumpFrame(
  WidgetTester tester, {
  required Widget child,
  required Size size,
  Color background = WiseColors.bg,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: motionfitTheme(),
      home: Scaffold(
        backgroundColor: background,
        body: Center(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadInterFonts);

  testWidgets('step ring golden', (tester) async {
    await _pumpFrame(
      tester,
      size: const Size(280, 280),
      background: WiseColors.heroSurface,
      child: const StepRing(
        progress: 0.68,
        child: Text(
          '8,240',
          style: TextStyle(
            fontFamily: wiseFontFamily,
            fontWeight: FontWeight.w900,
            fontSize: 56,
            color: WiseColors.accent,
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/step_ring.png'),
    );
  });

  testWidgets('floating navigation golden', (tester) async {
    await _pumpFrame(
      tester,
      size: const Size(390, 96),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: FloatingNavBar(
            selected: TopDestination.workouts,
            onSelect: _ignoreDestination,
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/floating_nav.png'),
    );
  });

  testWidgets('rows golden', (tester) async {
    await _pumpFrame(
      tester,
      size: const Size(390, 360),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            WiseCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: <Widget>[
                  StepHistoryRow(
                    record: const DailySteps(
                      activityDate: '2026-07-11',
                      steps: 8240,
                      source: DailySteps.sourceSensor,
                    ),
                    onTap: _noop,
                  ),
                  StepHistoryRow(
                    record: const DailySteps(
                      activityDate: '2026-07-10',
                      steps: 4321,
                      source: DailySteps.sourceManual,
                    ),
                    onTap: _noop,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            WorkoutRow(
              workout: const Workout(
                workoutType: 'Running',
                workoutDate: '2026-07-11',
                durationMinutes: 32,
                durationSeconds: 1945,
                stepCount: 4321,
              ),
              onTap: _noop,
              onDelete: _noop,
            ),
            const SizedBox(height: 8),
            WorkoutRow(
              workout: const Workout(
                workoutType: 'Yoga',
                workoutDate: '2026-07-10',
                durationMinutes: 45,
                notes: 'Evening flow',
              ),
              onTap: _noop,
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/rows.png'),
    );
  });

  testWidgets('charts golden', (tester) async {
    await _pumpFrame(
      tester,
      size: const Size(390, 480),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            WiseCard(
              containerColor: WiseColors.heroSurface,
              child: WiseBarChart(
                values: <double>[4200, 7800, 3100, 9600, 5400, 8200, 6100],
                labels: <String>[
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun',
                ],
                goalValue: 8000,
                highlightIndex: 5,
                labelColor: WiseColors.textSecondary,
              ),
            ),
            SizedBox(height: 8),
            WiseCard(
              child: WiseLineChart(
                values: <double>[12, 30, 18, 45, 25, 40, 30],
                labels: <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'],
                goalValue: 30,
              ),
            ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/charts.png'),
    );
  });

  testWidgets('design system showcase golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const DesignSystemGalleryApp());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DesignSystemGalleryApp),
      matchesGoldenFile('goldens/showcase.png'),
    );
  });
}

void _noop() {}

void _ignoreDestination(TopDestination _) {}
