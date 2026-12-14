import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import 'core/utils/date_utils.dart';
import 'features/dashboard/presentation/today_screen.dart';
import 'features/goals/presentation/goals_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/progress/presentation/progress_screen.dart';
import 'features/running/presentation/running_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/steps/presentation/steps_screen.dart';
import 'features/workout_edit/presentation/workout_edit_screen.dart';
import 'features/workouts/presentation/workouts_screen.dart';
import 'shared/navigation/app_tab_scope.dart';
import 'shared/navigation/nav_return_notifier.dart';
import 'shared/navigation/top_destination.dart';

part 'app_router.g.dart';

final routerProvider = Provider<GoRouter>((Ref ref) {
  final router = GoRouter(routes: $appRoutes, initialLocation: '/');
  ref.onDispose(router.dispose);
  return router;
});

NavReturnNotifier _navReturnOf(BuildContext context) =>
    ProviderScope.containerOf(context, listen: false).read(navReturnProvider);

Future<void> _pushRoute(BuildContext context, GoRouteData route) async {
  final navReturn = _navReturnOf(context);
  await route.push<void>(context);
  navReturn.notifyReturned();
}

void _popOrGo(BuildContext context, String fallback) {
  final navReturn = _navReturnOf(context);
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
  } else {
    router.go(fallback);
  }
  navReturn.notifyReturned();
}

void _goTo(BuildContext context, String location) {
  final navReturn = _navReturnOf(context);
  GoRouter.of(context).go(location);
  navReturn.notifyReturned();
}

@TypedStatefulShellRoute<AppShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<TodayBranchData>(
      routes: <TypedRoute<RouteData>>[TypedGoRoute<TodayRouteData>(path: '/')],
    ),
    TypedStatefulShellBranch<WorkoutsBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<WorkoutsRouteData>(path: '/workouts'),
      ],
    ),
    TypedStatefulShellBranch<ProgressBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProgressRouteData>(path: '/progress'),
      ],
    ),
    TypedStatefulShellBranch<SettingsBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRouteData>(path: '/settings'),
      ],
    ),
  ],
)
class AppShellRouteData extends StatefulShellRouteData {
  const AppShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppTabShell(navigationShell: navigationShell);
  }
}

class TodayBranchData extends StatefulShellBranchData {
  const TodayBranchData();
}

class WorkoutsBranchData extends StatefulShellBranchData {
  const WorkoutsBranchData();
}

class ProgressBranchData extends StatefulShellBranchData {
  const ProgressBranchData();
}

class SettingsBranchData extends StatefulShellBranchData {
  const SettingsBranchData();
}

class AppTabShell extends StatelessWidget {
  const AppTabShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelect(BuildContext context, TopDestination destination) {
    final navReturn = _navReturnOf(context);
    switch (destination) {
      case TopDestination.today:
        navigationShell.goBranch(
          0,
          initialLocation: navigationShell.currentIndex == 0,
        );
      case TopDestination.workouts:
        navigationShell.goBranch(
          1,
          initialLocation: navigationShell.currentIndex == 1,
        );
      case TopDestination.progress:
        navigationShell.goBranch(
          2,
          initialLocation: navigationShell.currentIndex == 2,
        );
      case TopDestination.settings:
        navigationShell.goBranch(
          3,
          initialLocation: navigationShell.currentIndex == 3,
        );
      case TopDestination.run:
        unawaited(() async {
          await const RunRouteData().push<void>(context);
          navReturn.notifyReturned();
        }());
        return;
    }
    navReturn.notifyReturned();
  }

  @override
  Widget build(BuildContext context) {
    return AppTabScope(
      goTo: (TopDestination destination) => _onSelect(context, destination),
      child: navigationShell,
    );
  }
}

class TodayRouteData extends GoRouteData with $TodayRouteData {
  const TodayRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TodayScreen(
      onOnboardingRequired: () {
        unawaited(_pushRoute(context, const OnboardingRouteData()));
      },
      onAddWorkout: (String dateIso) {
        unawaited(_pushRoute(context, WorkoutEditRouteData(dateIso: dateIso)));
      },
      onOpenWorkout: (int workoutId) {
        unawaited(
          _pushRoute(context, WorkoutEditRouteData(workoutId: workoutId)),
        );
      },
      onOpenSteps: (String dateIso) {
        unawaited(_pushRoute(context, StepsRouteData(dateIso)));
      },
      onSelectTab: AppTabScope.of(context).goTo,
    );
  }
}

class WorkoutsRouteData extends GoRouteData with $WorkoutsRouteData {
  const WorkoutsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return WorkoutsScreen(
      onAddWorkout: () {
        unawaited(
          _pushRoute(
            context,
            WorkoutEditRouteData(dateIso: DateUtils.todayIso()),
          ),
        );
      },
      onOpenWorkout: (int workoutId) {
        unawaited(
          _pushRoute(context, WorkoutEditRouteData(workoutId: workoutId)),
        );
      },
      onSelectTab: AppTabScope.of(context).goTo,
    );
  }
}

class ProgressRouteData extends GoRouteData with $ProgressRouteData {
  const ProgressRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgressScreen(
      onOpenSteps: (String dateIso) {
        unawaited(_pushRoute(context, StepsRouteData(dateIso)));
      },
      onSelectTab: AppTabScope.of(context).goTo,
    );
  }
}

class SettingsRouteData extends GoRouteData with $SettingsRouteData {
  const SettingsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SettingsScreen(
      onEditGoals: () {
        unawaited(_pushRoute(context, const GoalsRouteData()));
      },
      onSelectTab: AppTabScope.of(context).goTo,
    );
  }
}

@TypedGoRoute<RunRouteData>(path: '/run')
class RunRouteData extends GoRouteData with $RunRouteData {
  const RunRouteData({
    @TypedQueryParameter(name: 'confirmStop') this.confirmStop = false,
  });

  final bool confirmStop;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return RunningScreen(
      confirmStop: confirmStop,
      onClose: () => _popOrGo(context, '/'),
    );
  }
}

@TypedGoRoute<StepsRouteData>(path: '/steps/:dateIso')
class StepsRouteData extends GoRouteData with $StepsRouteData {
  const StepsRouteData(this.dateIso);

  final String dateIso;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return StepsScreen(
      dateIso: dateIso,
      onBack: () => _popOrGo(context, '/'),
      onManageTracking: () => _goTo(context, '/settings'),
    );
  }
}

@TypedGoRoute<GoalsRouteData>(path: '/goals')
class GoalsRouteData extends GoRouteData with $GoalsRouteData {
  const GoalsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return GoalsScreen(
      onBack: () => _popOrGo(context, '/settings'),
      onDone: () => _popOrGo(context, '/settings'),
    );
  }
}

@TypedGoRoute<OnboardingRouteData>(path: '/onboarding')
class OnboardingRouteData extends GoRouteData with $OnboardingRouteData {
  const OnboardingRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return OnboardingScreen(onDone: () => _popOrGo(context, '/'));
  }
}

@TypedGoRoute<WorkoutEditRouteData>(path: '/workout')
class WorkoutEditRouteData extends GoRouteData with $WorkoutEditRouteData {
  const WorkoutEditRouteData({
    @TypedQueryParameter(name: 'workoutId') this.workoutId = 0,
    @TypedQueryParameter(name: 'dateIso') this.dateIso = '',
  });

  final int workoutId;
  final String dateIso;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return WorkoutEditScreen(
      workoutId: workoutId,
      dateIso: dateIso,
      onDone: () => _popOrGo(context, '/'),
    );
  }
}
