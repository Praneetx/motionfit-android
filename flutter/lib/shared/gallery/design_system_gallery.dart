import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_theme.dart';
import '../../core/theme/wise_typography.dart';
import '../../features/steps/domain/daily_steps.dart';
import '../../features/workouts/domain/workout.dart';
import '../navigation/top_destination.dart';
import '../widgets/empty_state.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/glass_surface.dart';
import '../widgets/goal_progress_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/status_pill.dart';
import '../widgets/step_history_row.dart';
import '../widgets/step_ring.dart';
import '../widgets/wise_buttons.dart';
import '../widgets/wise_card.dart';
import '../widgets/wise_charts.dart';
import '../widgets/wise_form_fields.dart';
import '../widgets/wise_switch_row.dart';
import '../widgets/workout_row.dart';

/// Widgetbook-style gallery of the Motionfit design system. Used by the golden
/// tests and as a manual reference screen.
class DesignSystemGalleryScreen extends StatefulWidget {
  const DesignSystemGalleryScreen({super.key});

  @override
  State<DesignSystemGalleryScreen> createState() =>
      _DesignSystemGalleryScreenState();
}

class _DesignSystemGalleryScreenState extends State<DesignSystemGalleryScreen> {
  final TextEditingController _stepsController = TextEditingController();
  TopDestination _destination = TopDestination.today;
  String _dropdownValue = 'Walking';
  bool _switchValue = true;

  @override
  void dispose() {
    _stepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const sampleSteps = DailySteps(
      activityDate: '2026-07-11',
      steps: 8240,
      source: DailySteps.sourceSensor,
    );
    const manualSteps = DailySteps(
      activityDate: '2026-07-10',
      steps: 4321,
      source: DailySteps.sourceManual,
    );
    const runningWorkout = Workout(
      workoutType: 'Running',
      workoutDate: '2026-07-11',
      durationMinutes: 32,
      durationSeconds: 1945,
      stepCount: 4321,
    );
    const manualWorkout = Workout(
      workoutType: 'Yoga',
      workoutDate: '2026-07-10',
      durationMinutes: 45,
      notes: 'Evening flow',
    );

    return Scaffold(
      backgroundColor: WiseColors.bg,
      body: WiseGlassBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(WiseDimens.screenMargin),
            children: <Widget>[
              const Text(
                'Motionfit design system',
                style: WiseType.screenTitle,
              ),
              const SizedBox(height: WiseDimens.spaceXs),
              const Text(
                'Colour roles, type styles and shared components.',
                style: WiseType.secondary,
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Colour'),
              const SizedBox(height: WiseDimens.spaceSm),
              const Wrap(
                spacing: WiseDimens.spaceSm,
                runSpacing: WiseDimens.spaceSm,
                children: <Widget>[
                  _Swatch('Accent', WiseColors.accent),
                  _Swatch('Bg', WiseColors.bg),
                  _Swatch('Surface', WiseColors.surface),
                  _Swatch('Raised', WiseColors.surfaceRaised),
                  _Swatch('Minutes', WiseColors.minutes),
                  _Swatch('Count', WiseColors.count),
                  _Swatch('Positive', WiseColors.positive),
                  _Swatch('Negative', WiseColors.negative),
                ],
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Typography'),
              const SizedBox(height: WiseDimens.spaceSm),
              const Text('8,240', style: WiseType.hero),
              const Text('Today', style: WiseType.screenTitle),
              const Text('Recent workouts', style: WiseType.sectionTitle),
              const Text('Body copy in Inter.', style: WiseType.body),
              const Text('Secondary line of copy.', style: WiseType.secondary),
              const Text('CAPTION · 12sp', style: WiseType.caption),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Buttons'),
              const SizedBox(height: WiseDimens.spaceSm),
              Wrap(
                spacing: WiseDimens.spaceSm,
                runSpacing: WiseDimens.spaceSm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  WisePrimaryButton(text: 'Save', onPressed: () {}),
                  WiseSecondaryButton(text: 'Cancel', onPressed: () {}),
                  WiseTertiaryButton(text: 'Log steps', onPressed: () {}),
                  const WiseDestructiveButton(text: 'Delete', onPressed: null),
                  WiseIconButton(
                    icon: Icons.add_rounded,
                    semanticLabel: 'Add',
                    onPressed: () {},
                  ),
                  WiseIconButton(
                    icon: Icons.add_rounded,
                    semanticLabel: 'Add accent',
                    tone: WiseIconButtonTone.accent,
                    onPressed: () {},
                  ),
                  WiseIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: 'Back',
                    tone: WiseIconButtonTone.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: WiseDimens.spaceMd),
              const Wrap(
                spacing: WiseDimens.spaceSm,
                runSpacing: WiseDimens.spaceSm,
                children: <Widget>[
                  StatusPill(
                    label: 'Active',
                    color: WiseColors.positive,
                    icon: Icons.check_rounded,
                  ),
                  StatusPill(label: 'App open only', color: WiseColors.warning),
                  StatusPill(label: 'Off', color: WiseColors.textSecondary),
                ],
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Cards'),
              const SizedBox(height: WiseDimens.spaceSm),
              const StatCard(
                label: 'Workout time',
                value: '45 min',
                caption: '75% of 60 min goal',
              ),
              const SizedBox(height: WiseDimens.spaceSm),
              const GlassCard(
                tone: GlassTone.hero,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Steps today', style: WiseType.overline),
                          Text(
                            '8,240',
                            style: TextStyle(
                              fontFamily: wiseFontFamily,
                              fontWeight: FontWeight.w900,
                              fontSize: 44,
                              color: WiseColors.accent,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    StepRing(
                      size: 72,
                      strokeWidth: 8,
                      progress: 0.68,
                      child: Text('68%', style: WiseType.label),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Form fields'),
              const SizedBox(height: WiseDimens.spaceSm),
              WiseTextField(
                label: 'Step total',
                hintText: 'e.g. 6500',
                controller: _stepsController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: WiseDimens.spaceMd),
              WiseDropdownField(
                label: 'Workout type',
                value: _dropdownValue,
                options: Workout.types,
                onSelect: (String value) =>
                    setState(() => _dropdownValue = value),
              ),
              const SizedBox(height: WiseDimens.spaceMd),
              WiseSwitchRow(
                label: 'Automatic step counting',
                checked: _switchValue,
                onToggle: (bool value) => setState(() => _switchValue = value),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Progress and ring'),
              const SizedBox(height: WiseDimens.spaceSm),
              WiseCard(
                containerColor: WiseColors.heroSurface,
                child: Column(
                  children: <Widget>[
                    StepRing(
                      progress: 0.72,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SizedBox(
                            width: WiseDimens.ringValueWidth,
                            child: Text(
                              '8,240',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: wiseFontFamily,
                                fontWeight: FontWeight.w900,
                                fontSize: 56,
                                color: WiseColors.accent,
                                fontFeatures: <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const Text(
                            'of 8,000 steps',
                            style: TextStyle(
                              fontFamily: wiseFontFamily,
                              fontSize: 14,
                              color: WiseColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: WiseDimens.spaceLg),
                    const GoalProgressBar(
                      progress: 0.75,
                      contentDescription: '75% of 60 min goal',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Charts'),
              const SizedBox(height: WiseDimens.spaceSm),
              const WiseCard(
                containerColor: WiseColors.heroSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Steps per day', style: WiseType.cardTitle),
                    SizedBox(height: WiseDimens.spaceSm),
                    WiseBarChart(
                      values: <double>[
                        4200,
                        7800,
                        3100,
                        9600,
                        5400,
                        8200,
                        6100,
                      ],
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
                      contentDescription:
                          'Chart with 7 bars. Highest value 9600.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: WiseDimens.spaceSm),
              const WiseCard(
                child: WiseLineChart(
                  values: <double>[12, 30, 18, 45, 25, 40, 30],
                  labels: <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'],
                  goalValue: 30,
                  contentDescription: 'Workout time chart',
                ),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Rows'),
              const SizedBox(height: WiseDimens.spaceSm),
              WiseCard(
                padding: const EdgeInsets.all(WiseDimens.spaceSm),
                child: Column(
                  children: <Widget>[
                    StepHistoryRow(
                      record: sampleSteps,
                      selected: true,
                      onTap: () {},
                    ),
                    StepHistoryRow(record: manualSteps, onTap: () {}),
                  ],
                ),
              ),
              const SizedBox(height: WiseDimens.spaceSm),
              WorkoutRow(
                workout: runningWorkout,
                onTap: () {},
                onDelete: () {},
              ),
              const SizedBox(height: WiseDimens.spaceSm),
              WorkoutRow(workout: manualWorkout, onTap: () {}),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Empty state'),
              const SizedBox(height: WiseDimens.spaceSm),
              WiseCard(
                child: EmptyState(
                  title: 'No workouts yet',
                  message: 'Add your first workout to see it here.',
                  actionLabel: 'Add workout',
                  onAction: () {},
                ),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
              const SectionHeader(title: 'Floating navigation'),
              const SizedBox(height: WiseDimens.spaceSm),
              FloatingNavBar(
                selected: _destination,
                onSelect: (TopDestination value) =>
                    setState(() => _destination = value),
              ),
              const SizedBox(height: WiseDimens.spaceXl),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(WiseDimens.radiusMd),
              border: Border.all(
                color: WiseColors.hairline,
                width: WiseDimens.hairline,
              ),
            ),
          ),
          const SizedBox(height: WiseDimens.spaceXxs),
          Text(label, style: WiseType.caption, maxLines: 1),
        ],
      ),
    );
  }
}

/// Wraps the gallery in the production theme for previews and tests.
class DesignSystemGalleryApp extends StatelessWidget {
  const DesignSystemGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motionfit design system',
      debugShowCheckedModeBanner: false,
      theme: motionfitTheme(),
      home: const DesignSystemGalleryScreen(),
    );
  }
}
