import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';

/// The five floating-pill destinations, in display order. Steps is deliberately
/// absent: it stays a detail screen reached from Today or Progress.
enum TopDestination {
  today(AppStrings.navToday, Icons.home, 'nav_today'),
  run(AppStrings.navRun, Icons.directions_run, 'nav_run'),
  workouts(AppStrings.navWorkouts, Icons.fitness_center, 'nav_workouts'),
  progress(AppStrings.navProgress, Icons.bar_chart, 'nav_progress'),
  settings(AppStrings.navSettings, Icons.settings, 'nav_settings');

  const TopDestination(this.label, this.icon, this.testTag);

  final String label;
  final IconData icon;
  final String testTag;
}
