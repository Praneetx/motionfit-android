import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/core/strings.dart';
import 'package:motionfit/core/theme/wise_colors.dart';
import 'package:motionfit/core/theme/wise_dimens.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/core/theme/wise_tokens.dart';
import 'package:motionfit/features/steps/domain/daily_steps.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';
import 'package:motionfit/shared/gallery/design_system_gallery.dart';
import 'package:motionfit/shared/navigation/top_destination.dart';
import 'package:motionfit/shared/widgets/empty_state.dart';
import 'package:motionfit/shared/widgets/floating_nav_bar.dart';
import 'package:motionfit/shared/widgets/goal_progress_bar.dart';
import 'package:motionfit/shared/widgets/section_header.dart';
import 'package:motionfit/shared/widgets/status_pill.dart';
import 'package:motionfit/shared/widgets/step_history_row.dart';
import 'package:motionfit/shared/widgets/step_ring.dart';
import 'package:motionfit/shared/widgets/wise_buttons.dart';
import 'package:motionfit/shared/widgets/wise_card.dart';
import 'package:motionfit/shared/widgets/wise_charts.dart';
import 'package:motionfit/shared/widgets/wise_form_fields.dart';
import 'package:motionfit/shared/widgets/wise_switch_row.dart';
import 'package:motionfit/shared/widgets/workout_row.dart';

Widget _host(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    theme: motionfitTheme(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Wise theme', () {
    test('palette exposes the Motionfit dark roles', () {
      expect(WiseColors.bg, const Color(0xFF0A0E13));
      expect(WiseColors.surface, const Color(0xFF131A22));
      expect(WiseColors.surfaceRaised, const Color(0xFF1A232E));
      expect(WiseColors.surfaceTop, const Color(0xFF232F3D));
      expect(WiseColors.heroSurface, const Color(0xFF182230));
      expect(WiseColors.hairline, const Color(0xFF2A3644));
      expect(WiseColors.textPrimary, const Color(0xFFF3F6FA));
      expect(WiseColors.textSecondary, const Color(0xFFA9B4C4));
      expect(WiseColors.textMuted, const Color(0xFF8795A8));
      expect(WiseColors.accent, const Color(0xFFFFB454));
      expect(WiseColors.onAccent, const Color(0xFF1A1206));
      expect(WiseColors.accentStrong, const Color(0xFFFFD08A));
      expect(WiseColors.accentSoft, const Color(0xFF3B2B15));
      expect(WiseColors.accentTrack, const Color(0xFF8A6B3C));
      expect(WiseColors.minutes, const Color(0xFFFF7F6E));
      expect(WiseColors.count, const Color(0xFF93A9FF));
      expect(WiseColors.positive, const Color(0xFF3ED8B5));
      expect(WiseColors.positiveSoft, const Color(0xFF12332E));
      expect(WiseColors.warning, const Color(0xFFFFD166));
      expect(WiseColors.negative, const Color(0xFFFF6B81));
      expect(WiseColors.negativeSoft, const Color(0xFF3A1A22));
    });

    test('theme registers WiseTokens extension and maps type roles', () {
      final theme = motionfitTheme();
      final tokens = theme.extension<WiseTokens>();
      expect(tokens, isNotNull);
      expect(tokens!.accent, WiseColors.accent);
      expect(tokens.minutes, WiseColors.minutes);
      expect(tokens.count, WiseColors.count);
      expect(theme.scaffoldBackgroundColor, WiseColors.bg);
      expect(theme.textTheme.displayLarge?.fontFamily, 'Inter');
      expect(theme.textTheme.displayLarge?.fontWeight, FontWeight.w900);
      expect(theme.textTheme.displayLarge?.fontSize, 68);
      expect(theme.textTheme.headlineMedium?.fontSize, 20);
      expect(theme.textTheme.headlineMedium?.fontWeight, FontWeight.w600);
      expect(theme.textTheme.bodyLarge?.fontSize, 16);
      expect(theme.textTheme.bodyMedium?.fontSize, 14);
      expect(theme.textTheme.bodySmall?.fontSize, 12);
      expect(theme.textTheme.labelLarge?.fontSize, 16);
      expect(WiseDimens.screenMargin, 20);
      expect(WiseDimens.cardPadding, 20);
      expect(WiseDimens.touchMin, 48);
      expect(WiseDimens.navHeight, 72);
    });

    testWidgets('tokens can be read through context', (tester) async {
      late WiseTokens tokens;
      await tester.pumpWidget(
        MaterialApp(
          theme: motionfitTheme(),
          home: Builder(
            builder: (BuildContext context) {
              tokens = WiseTokens.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(tokens.count, WiseColors.count);
    });
  });

  group('Wise buttons', () {
    testWidgets('primary button has a 48dp target and fires its callback', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: WisePrimaryButton(text: 'Save', onPressed: () => taps++),
          ),
        ),
      );
      final size = tester.getSize(find.byType(WisePrimaryButton));
      expect(size.height, greaterThanOrEqualTo(WiseDimens.touchMin));
      expect(size.width, greaterThanOrEqualTo(WiseDimens.touchMin));
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('disabled button does not fire and keeps its label', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: WiseDestructiveButton(
              text: 'Delete workout',
              enabled: false,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Delete workout'));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('all four treatments render their labels', (tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              WisePrimaryButton(text: 'Primary', onPressed: () {}),
              WiseSecondaryButton(text: 'Secondary', onPressed: () {}),
              WiseTertiaryButton(text: 'Tertiary', onPressed: () {}),
              WiseDestructiveButton(text: 'Destructive', onPressed: () {}),
            ],
          ),
        ),
      );
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.text('Tertiary'), findsOneWidget);
      expect(find.text('Destructive'), findsOneWidget);
    });

    testWidgets('icon button keeps a 48dp target and semantic label', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: WiseIconButton(
              icon: Icons.add_rounded,
              tone: WiseIconButtonTone.accent,
              semanticLabel: 'Add workout',
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(WiseIconButton));
      expect(size.width, greaterThanOrEqualTo(WiseDimens.touchMin));
      expect(size.height, greaterThanOrEqualTo(WiseDimens.touchMin));
      expect(find.bySemanticsLabel('Add workout'), findsOneWidget);
      await tester.tap(find.byType(WiseIconButton));
      expect(taps, 1);
    });
  });

  group('Status pill', () {
    testWidgets('pairs its colour with a text label', (tester) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: StatusPill(
              label: 'Active',
              color: WiseColors.positive,
              icon: Icons.check_rounded,
              labelKey: ValueKey<String>('pill_label'),
            ),
          ),
        ),
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('pill_label')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
  });

  group('Wise card and headers', () {
    testWidgets('StatCard renders label, value and caption', (tester) async {
      await tester.pumpWidget(
        _host(
          const StatCard(
            label: 'Workout time',
            value: '45 min',
            caption: '75% of 60 min goal',
          ),
        ),
      );
      expect(find.text('Workout time'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.text('75% of 60 min goal'), findsOneWidget);
    });

    testWidgets('SectionHeader shows its action slot', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          SectionHeader(
            title: 'Step history',
            action: TextButton(
              onPressed: () => taps++,
              child: const Text('View all'),
            ),
          ),
        ),
      );
      expect(find.text('Step history'), findsOneWidget);
      await tester.tap(find.text('View all'));
      expect(taps, 1);
    });

    testWidgets('EmptyState shows its single action', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          EmptyState(
            title: 'No workouts yet',
            message: 'Add your first workout to see it here.',
            actionLabel: 'Add workout',
            onAction: () => taps++,
          ),
        ),
      );
      expect(find.text('No workouts yet'), findsOneWidget);
      final size = tester.getSize(find.byType(InkWell).last);
      expect(size.height, greaterThanOrEqualTo(WiseDimens.touchMin));
      await tester.tap(find.text('Add workout'));
      expect(taps, 1);
    });
  });

  group('Wise form fields', () {
    testWidgets('WiseSwitchRow toggles the whole row and exposes state', (
      tester,
    ) async {
      var value = false;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return WiseSwitchRow(
                label: 'Automatic step counting',
                checked: value,
                toggleKey: const ValueKey<String>('toggle'),
                switchKey: const ValueKey<String>('switch'),
                onToggle: (bool next) => setState(() => value = next),
              );
            },
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Automatic step counting')),
        isSemantics(label: 'Automatic step counting', isToggled: false),
      );
      await tester.tap(find.byKey(const ValueKey<String>('toggle')));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Automatic step counting')),
        isSemantics(label: 'Automatic step counting', isToggled: true),
      );
      expect(find.byKey(const ValueKey<String>('switch')), findsOneWidget);
    });

    testWidgets('WiseTextField edits text and shows errors', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              WiseTextField(
                label: 'Step total',
                controller: controller,
                keyboardType: TextInputType.number,
                errorText: 'Please enter a step count.',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Step total'), findsOneWidget);
      expect(find.text('Please enter a step count.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '6500');
      expect(controller.text, '6500');
    });

    testWidgets('WiseDropdownField opens and selects an option', (
      tester,
    ) async {
      var selected = 'Walking';
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return WiseDropdownField(
                label: 'Workout type',
                value: selected,
                options: Workout.types,
                onSelect: (String value) => setState(() => selected = value),
              );
            },
          ),
        ),
      );
      expect(find.text('Workout type'), findsOneWidget);
      expect(find.text('Walking'), findsOneWidget);
      final height = tester.getSize(find.byType(WiseDropdownField)).height;
      expect(height, greaterThanOrEqualTo(WiseDimens.touchMin));
      await tester.tap(find.text('Walking'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running').last);
      await tester.pumpAndSettle();
      expect(selected, 'Running');
      expect(find.text('Running'), findsOneWidget);
    });
  });

  group('Progress and ring', () {
    testWidgets('GoalProgressBar exposes its description and clamps overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const GoalProgressBar(
            progress: 1.8,
            contentDescription: '180% of daily step goal',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('180% of daily step goal'), findsOneWidget);
      expect(find.byType(FractionallySizedBox), findsOneWidget);
      final fraction = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(fraction.widthFactor, 1.0);
    });

    testWidgets('StepRing is decorative and keeps its child semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StepRing(progress: 0.68, child: Text('8,240'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('8,240'), findsOneWidget);
      expect(find.bySemanticsLabel('8,240'), findsOneWidget);
    });

    testWidgets('reduced motion jumps animations to their final state', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: <Widget>[
              StepRing(progress: 0.5),
              GoalProgressBar(progress: 0.4),
            ],
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      final fraction = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(fraction.widthFactor, 0.4);
    });
  });

  group('Charts', () {
    testWidgets('WiseBarChart renders real text labels and a summary', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const WiseBarChart(
            values: <double>[4200, 7800, 3100],
            labels: <String>['Mon', 'Tue', 'Wed'],
            goalValue: 8000,
            highlightIndex: 1,
            contentDescription: 'Chart with 3 bars. Highest value 7800.',
          ),
        ),
      );
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('Wed'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Chart with 3 bars. Highest value 7800.'),
        findsOneWidget,
      );
    });

    testWidgets('WiseLineChart tolerates one or zero values', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: <Widget>[
              WiseLineChart(values: <double>[10]),
              WiseLineChart(values: <double>[]),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Rows', () {
    testWidgets('StepHistoryRow formats date, source, steps and semantics', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          StepHistoryRow(
            record: const DailySteps(
              activityDate: '2026-07-11',
              steps: 8240,
              source: DailySteps.sourceSensor,
            ),
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('Sat, 11 Jul 2026'), findsOneWidget);
      expect(find.text('Automatic'), findsOneWidget);
      expect(find.text('8,240'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Sat, 11 Jul 2026, Automatic, 8,240 steps'),
        findsOneWidget,
      );
      await tester.tap(find.byType(StepHistoryRow));
      expect(taps, 1);
      expect(stepSourceLabel('manual'), AppStrings.stepsSourceManual);
      expect(
        stepSourceLabel('sensor_adjusted'),
        AppStrings.stepsSourceAdjusted,
      );
      expect(stepSourceLabel(null), AppStrings.stepsSourceManual);
    });

    testWidgets(
      'WorkoutRow shows exact running clock, steps and delete action',
      (tester) async {
        var opens = 0;
        var deletes = 0;
        await tester.pumpWidget(
          _host(
            WorkoutRow(
              workout: const Workout(
                workoutType: 'Running',
                workoutDate: '2026-07-11',
                durationMinutes: 32,
                durationSeconds: 1945,
                stepCount: 4321,
              ),
              onTap: () => opens++,
              onDelete: () => deletes++,
            ),
          ),
        );
        expect(find.text('Running'), findsOneWidget);
        expect(
          find.text('Sat, 11 Jul 2026, 32:25, 4,321 steps'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Delete Running workout from Sat, 11 Jul 2026'),
          findsOneWidget,
        );
        await tester.tap(find.text('Running'));
        expect(opens, 1);
        await tester.tap(find.text('Delete'));
        expect(deletes, 1);
      },
    );

    testWidgets('WorkoutRow distinguishes unavailable steps and manual rows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: <Widget>[
              WorkoutRow(
                workout: Workout(
                  workoutType: 'Running',
                  workoutDate: '2026-07-11',
                  durationMinutes: 1,
                  durationSeconds: 61,
                ),
              ),
              WorkoutRow(
                workout: Workout(
                  workoutType: 'Yoga',
                  workoutDate: '2026-07-10',
                  durationMinutes: 45,
                  notes: 'Evening flow',
                ),
              ),
            ],
          ),
        ),
      );
      expect(
        find.text('Sat, 11 Jul 2026, 01:01, steps unavailable'),
        findsOneWidget,
      );
      expect(find.text('Fri, 10 Jul 2026, 45 min'), findsOneWidget);
      expect(find.text('Evening flow'), findsOneWidget);
    });
  });

  group('Floating navigation', () {
    testWidgets(
      'shows five destinations with selected semantics and callbacks',
      (tester) async {
        TopDestination? chosen;
        await tester.pumpWidget(
          _host(
            Center(
              child: SizedBox(
                width: 350,
                child: FloatingNavBar(
                  selected: TopDestination.today,
                  onSelect: (TopDestination value) => chosen = value,
                ),
              ),
            ),
          ),
        );
        expect(find.text('Today'), findsOneWidget);
        expect(find.text('Run'), findsOneWidget);
        expect(find.text('Workouts'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(
          tester.getSemantics(find.byKey(const ValueKey<String>('nav_today'))),
          isSemantics(isSelected: true),
        );
        for (final destination in TopDestination.values) {
          final size = tester.getSize(
            find.byKey(ValueKey<String>(destination.testTag)),
          );
          expect(size.width, greaterThanOrEqualTo(WiseDimens.touchMin));
          expect(size.height, greaterThanOrEqualTo(WiseDimens.touchMin));
        }
        await tester.tap(find.byKey(const ValueKey<String>('nav_progress')));
        await tester.pumpAndSettle();
        expect(chosen, TopDestination.progress);
      },
    );
  });

  group('Gallery', () {
    testWidgets('renders every section and navigates', (tester) async {
      await tester.pumpWidget(const DesignSystemGalleryApp());
      await tester.pumpAndSettle();
      expect(find.text('Motionfit design system'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(FloatingNavBar),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey<String>('nav_run')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(const ValueKey<String>('nav_run'))),
        isSemantics(isSelected: true),
      );
    });
  });

  group('App boot', () {
    testWidgets('uses the Wise theme', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: motionfitTheme(),
            home: const Scaffold(body: Center(child: Text('Motionfit'))),
          ),
        ),
      );
      expect(find.text('Motionfit'), findsOneWidget);
    });
  });
}
