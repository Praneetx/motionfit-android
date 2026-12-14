// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $appShellRouteData,
  $runRouteData,
  $stepsRouteData,
  $goalsRouteData,
  $onboardingRouteData,
  $workoutEditRouteData,
];

RouteBase get $appShellRouteData => StatefulShellRouteData.$route(
  factory: $AppShellRouteDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/',
          hasOverriddenOnExit: false,
          factory: $TodayRouteData._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/workouts',
          hasOverriddenOnExit: false,
          factory: $WorkoutsRouteData._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/progress',
          hasOverriddenOnExit: false,
          factory: $ProgressRouteData._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/settings',
          hasOverriddenOnExit: false,
          factory: $SettingsRouteData._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteDataExtension on AppShellRouteData {
  static AppShellRouteData _fromState(GoRouterState state) =>
      const AppShellRouteData();
}

mixin $TodayRouteData on GoRouteData {
  static TodayRouteData _fromState(GoRouterState state) =>
      const TodayRouteData();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $WorkoutsRouteData on GoRouteData {
  static WorkoutsRouteData _fromState(GoRouterState state) =>
      const WorkoutsRouteData();

  @override
  String get location => GoRouteData.$location('/workouts');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProgressRouteData on GoRouteData {
  static ProgressRouteData _fromState(GoRouterState state) =>
      const ProgressRouteData();

  @override
  String get location => GoRouteData.$location('/progress');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRouteData on GoRouteData {
  static SettingsRouteData _fromState(GoRouterState state) =>
      const SettingsRouteData();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $runRouteData => GoRouteData.$route(
  path: '/run',
  hasOverriddenOnExit: false,
  factory: $RunRouteData._fromState,
);

mixin $RunRouteData on GoRouteData {
  static RunRouteData _fromState(GoRouterState state) => RunRouteData(
    confirmStop:
        _$convertMapValue(
          'confirmStop',
          state.uri.queryParameters,
          _$boolConverter,
        ) ??
        false,
  );

  RunRouteData get _self => this as RunRouteData;

  @override
  String get location => GoRouteData.$location(
    '/run',
    queryParams: {
      if (_self.confirmStop != false)
        'confirmStop': _self.confirmStop.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}

RouteBase get $stepsRouteData => GoRouteData.$route(
  path: '/steps/:dateIso',
  hasOverriddenOnExit: false,
  factory: $StepsRouteData._fromState,
);

mixin $StepsRouteData on GoRouteData {
  static StepsRouteData _fromState(GoRouterState state) =>
      StepsRouteData(state.pathParameters['dateIso']!);

  StepsRouteData get _self => this as StepsRouteData;

  @override
  String get location =>
      GoRouteData.$location('/steps/${Uri.encodeComponent(_self.dateIso)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $goalsRouteData => GoRouteData.$route(
  path: '/goals',
  hasOverriddenOnExit: false,
  factory: $GoalsRouteData._fromState,
);

mixin $GoalsRouteData on GoRouteData {
  static GoalsRouteData _fromState(GoRouterState state) =>
      const GoalsRouteData();

  @override
  String get location => GoRouteData.$location('/goals');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRouteData => GoRouteData.$route(
  path: '/onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRouteData._fromState,
);

mixin $OnboardingRouteData on GoRouteData {
  static OnboardingRouteData _fromState(GoRouterState state) =>
      const OnboardingRouteData();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $workoutEditRouteData => GoRouteData.$route(
  path: '/workout',
  hasOverriddenOnExit: false,
  factory: $WorkoutEditRouteData._fromState,
);

mixin $WorkoutEditRouteData on GoRouteData {
  static WorkoutEditRouteData _fromState(GoRouterState state) =>
      WorkoutEditRouteData(
        workoutId:
            _$convertMapValue(
              'workoutId',
              state.uri.queryParameters,
              int.parse,
            ) ??
            0,
        dateIso: state.uri.queryParameters['dateIso'] ?? '',
      );

  WorkoutEditRouteData get _self => this as WorkoutEditRouteData;

  @override
  String get location => GoRouteData.$location(
    '/workout',
    queryParams: {
      if (_self.workoutId != 0) 'workoutId': _self.workoutId.toString(),
      if (_self.dateIso != '') 'dateIso': _self.dateIso,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
