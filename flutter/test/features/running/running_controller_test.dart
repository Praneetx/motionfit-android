import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/providers.dart';
import 'package:motionfit/core/utils/result.dart';
import 'package:motionfit/features/running/domain/running_session_controller.dart';
import 'package:motionfit/features/running/presentation/running_controller.dart';
import 'package:motionfit/platform/platform_services.dart';

class _FakeTracker implements RunningTracker {
  bool failSnapshot = false;
  final RunningSnapshot snapshot = const RunningSnapshot(
    status: RunningSnapshotStatus.running,
    durationMs: 42000,
    stepCount: 12,
    cadence: 2,
    sensorAvailable: true,
    foregroundTracking: true,
    notificationsAllowed: true,
    startedAt: '2026-12-16T08:00:00',
  );
  final StreamController<RunningSnapshot> _snapshots =
      StreamController<RunningSnapshot>.broadcast();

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
  Future<RunningEnvironment> environment() async => const RunningEnvironment(
    sensorAvailable: true,
    activityPermissionGranted: true,
    notificationsAllowed: true,
  );

  @override
  Future<OperationResult> startRun() async => OperationResult.ok();

  @override
  Future<OperationResult> pauseRun() async => OperationResult.ok();

  @override
  Future<OperationResult> resumeRun() async => OperationResult.ok();

  @override
  Future<RunningFinishResult> finishRun() async => const RunningFinishResult(
    ok: true,
    durationMs: 42000,
    stepCount: 12,
  );

  @override
  Future<OperationResult> discardRun() async => OperationResult.ok();

  @override
  Future<RunningSnapshot> requestFinishSnapshot() async => snapshot;

  @override
  Future<void> refresh() async {}

  Future<void> dispose() => _snapshots.close();
}

void main() {
  test('pending stop request survives a failed connect and retry', () async {
    final fake = _FakeTracker()..failSnapshot = true;
    addTearDown(fake.dispose);
    final container = ProviderContainer(
      overrides: [runningTrackerProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    final keepAlive = container.listen(runningControllerProvider, (_, _) {});
    addTearDown(keepAlive.close);
    final notifier = container.read(runningControllerProvider.notifier);

    await notifier.start();
    var state = container.read(runningControllerProvider);
    expect(state.error, isNotNull);
    expect(state.connected, isFalse);

    await notifier.requestStopWhenConnected();
    expect(container.read(runningControllerProvider).stopConfirmation, isNull);

    fake.failSnapshot = false;
    await notifier.retry();
    state = container.read(runningControllerProvider);
    expect(state.error, isNull);
    expect(state.connected, isTrue);
    expect(state.stopConfirmation, isNotNull);
    expect(state.stopConfirmation!.durationMs, 42000);

    await notifier.stop();
  });
}
