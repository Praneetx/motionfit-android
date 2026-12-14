import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/strings.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/core/utils/result.dart';
import 'package:motionfit/features/running/domain/running_session_controller.dart';
import 'package:motionfit/features/running/presentation/running_screen.dart';
import 'package:motionfit/platform/platform_services.dart';

class _FakeRunningTracker implements RunningTracker {
  RunningSnapshot snapshot = const RunningSnapshot(
    status: RunningSnapshotStatus.ready,
    durationMs: 0,
    stepCount: null,
    cadence: null,
    sensorAvailable: true,
    foregroundTracking: true,
    notificationsAllowed: true,
    startedAt: null,
  );
  RunningEnvironment environmentInfo = const RunningEnvironment(
    sensorAvailable: true,
    activityPermissionGranted: true,
    notificationsAllowed: true,
  );
  final StreamController<RunningSnapshot> _snapshots =
      StreamController<RunningSnapshot>.broadcast();
  bool failSnapshot = false;
  bool finishOk = true;
  int finishCalls = 0;
  int discardCalls = 0;

  void _emit(RunningSnapshot next) {
    snapshot = next;
    _snapshots.add(next);
  }

  RunningSnapshot _copy({
    required RunningSnapshotStatus status,
    int? durationMs,
    int? stepCount,
    int? cadence,
  }) => RunningSnapshot(
    status: status,
    durationMs: durationMs ?? snapshot.durationMs,
    stepCount: stepCount ?? snapshot.stepCount,
    cadence: cadence ?? snapshot.cadence,
    sensorAvailable: snapshot.sensorAvailable,
    foregroundTracking: snapshot.foregroundTracking,
    notificationsAllowed: snapshot.notificationsAllowed,
    startedAt: snapshot.startedAt,
  );

  Future<void> dispose() => _snapshots.close();

  @override
  Future<RunningSnapshot> getSnapshot() async {
    if (failSnapshot) {
      throw StateError('tracker unavailable');
    }
    return snapshot;
  }

  @override
  Stream<RunningSnapshot> watchSnapshots() => _snapshots.stream;

  @override
  Future<RunningEnvironment> environment() async => environmentInfo;

  @override
  Future<OperationResult> startRun() async {
    _emit(
      _copy(status: RunningSnapshotStatus.running, stepCount: 0, cadence: 0),
    );
    return OperationResult.ok();
  }

  @override
  Future<OperationResult> pauseRun() async {
    _emit(_copy(status: RunningSnapshotStatus.paused, cadence: null));
    return OperationResult.ok();
  }

  @override
  Future<OperationResult> resumeRun() async {
    _emit(_copy(status: RunningSnapshotStatus.running, cadence: 0));
    return OperationResult.ok();
  }

  @override
  Future<RunningFinishResult> finishRun() async {
    finishCalls++;
    if (!finishOk) {
      return const RunningFinishResult(ok: false, message: 'disk full');
    }
    return RunningFinishResult(
      ok: true,
      durationMs: snapshot.durationMs,
      stepCount: snapshot.stepCount,
    );
  }

  @override
  Future<OperationResult> discardRun() async {
    discardCalls++;
    _emit(_copy(status: RunningSnapshotStatus.ready, durationMs: 0));
    return OperationResult.ok();
  }

  @override
  Future<RunningSnapshot> requestFinishSnapshot() async => snapshot;

  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets('running flow: start, pause, stop confirm, save', (tester) async {
    final fake = _FakeRunningTracker();
    addTearDown(fake.dispose);
    final container = ProviderContainer(
      overrides: [runningTrackerProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    var closed = 0;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: RunningScreen(confirmStop: false, onClose: () => closed++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.runningStateReady), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('running_start')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('running_start')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.runningStateRunning), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('running_pause_resume')),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_pause_resume')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('running_pause_resume')),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.runningStatePaused), findsOneWidget);
    expect(find.text(AppStrings.runningResume), findsOneWidget);
    expect(fake.snapshot.status, RunningSnapshotStatus.paused);

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_stop')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('running_stop')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.runningStopConfirmTitle), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('running_stop_confirm')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('running_summary_card')),
      findsOneWidget,
    );
    expect(fake.finishCalls, 1);

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_summary_done')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('running_summary_done')),
    );
    await tester.pumpAndSettle();
    expect(closed, 1);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('stop dialog cancel keeps running', (tester) async {
    final fake = _FakeRunningTracker();
    addTearDown(fake.dispose);
    final container = ProviderContainer(
      overrides: [runningTrackerProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: RunningScreen(confirmStop: false, onClose: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('running_start')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_stop')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('running_stop')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('running_stop_dismiss')),
    );
    await tester.pumpAndSettle();
    expect(fake.finishCalls, 0);
    expect(find.text(AppStrings.runningStateRunning), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('interrupted run can be discarded after confirmation', (
    tester,
  ) async {
    final fake = _FakeRunningTracker()
      ..snapshot = const RunningSnapshot(
        status: RunningSnapshotStatus.interrupted,
        durationMs: 65000,
        stepCount: 120,
        cadence: null,
        sensorAvailable: true,
        foregroundTracking: false,
        notificationsAllowed: true,
        startedAt: null,
      );
    addTearDown(fake.dispose);
    final container = ProviderContainer(
      overrides: [runningTrackerProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: RunningScreen(confirmStop: false, onClose: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('running_recovery_card')),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_recovery_discard')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('running_recovery_discard')),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.runningDiscardTitle), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('running_discard_confirm')),
    );
    await tester.pumpAndSettle();
    expect(fake.discardCalls, 1);
    expect(find.byKey(const ValueKey<String>('running_start')), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tracker failure shows error card and retry recovers', (
    tester,
  ) async {
    final fake = _FakeRunningTracker()..failSnapshot = true;
    addTearDown(fake.dispose);
    final container = ProviderContainer(
      overrides: [runningTrackerProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: motionfitTheme(),
          home: RunningScreen(confirmStop: false, onClose: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('running_error_card')),
      findsOneWidget,
    );

    fake.failSnapshot = false;
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('running_retry')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('running_retry')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('running_error_card')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('running_start')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
