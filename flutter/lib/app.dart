import 'dart:async';

import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'core/providers.dart';
import 'core/strings.dart';
import 'core/theme/wise_colors.dart';
import 'core/theme/wise_theme.dart';
import 'features/running/presentation/running_controller.dart';
import 'platform/platform_services.dart';

class MotionfitApp extends ConsumerStatefulWidget {
  const MotionfitApp({super.key});

  @override
  ConsumerState<MotionfitApp> createState() => _MotionfitAppState();
}

class _MotionfitAppState extends ConsumerState<MotionfitApp> {
  StreamSubscription<LaunchRequest>? _launchSubscription;

  @override
  void initState() {
    super.initState();
    _launchSubscription = ref
        .read(platformServicesProvider)
        .launchRequests
        .listen(_onLaunchRequest);
  }

  @override
  void dispose() {
    _launchSubscription?.cancel();
    super.dispose();
  }

  void _onLaunchRequest(LaunchRequest request) {
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.idle) {
      _navigateFor(request);
      return;
    }
    binding.addPostFrameCallback((_) {
      if (mounted) {
        _navigateFor(request);
      }
    });
  }

  void _navigateFor(LaunchRequest request) {
    if (!mounted) {
      return;
    }
    final router = ref.read(routerProvider);
    final String location;
    switch (request.target) {
      case LaunchTarget.run:
        if (request.confirmStop &&
            router.routerDelegate.currentConfiguration.uri.path == '/run') {
          unawaited(
            ref
                .read(runningControllerProvider.notifier)
                .requestStopWhenConnected(),
          );
          return;
        }
        location = request.confirmStop ? '/run?confirmStop=true' : '/run';
      case LaunchTarget.workouts:
        location = '/workouts';
      case LaunchTarget.progress:
        location = '/progress';
      case LaunchTarget.workout:
        final id = request.workoutId;
        location = id != null && id > 0
            ? '/workout?workoutId=$id'
            : '/workouts';
    }
    router.go(location);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: motionfitTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (BuildContext context, Widget? child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: WiseColors.transparent,
            systemNavigationBarColor: WiseColors.bg,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
