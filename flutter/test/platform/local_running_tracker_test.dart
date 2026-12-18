import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/utils/date_utils.dart';
import 'package:motionfit/features/running/data/running_session_repository.dart';
import 'package:motionfit/features/running/domain/running_session_controller.dart';
import 'package:motionfit/platform/local_running_tracker.dart';
import 'package:motionfit/platform/platform_services.dart';

import '../support/test_database.dart';

class _FakeStepSource implements StepCounterSource {
  int? raw = 0;
  int elapsedMs = 0;

  @override
  Future<int?> readRawSteps() async => raw;

  @override
  int elapsedNowMs() => elapsedMs;
}

void main() {
  test('session from an earlier process is marked interrupted on load', () async {
    final db = await openTestDatabase();
    final repository = RunningSessionRepository(db);
    expect(
      (await repository.start(DateUtils.nowTimestamp(), 600000, 11, 100))
          .isSuccess,
      isTrue,
    );
    expect((await repository.update(720000, 0, 100)).isSuccess, isTrue);
    final source = _FakeStepSource()
      ..raw = 100
      ..elapsedMs = 900000;
    final tracker = LocalRunningTracker(
      repository: repository,
      stepSource: source,
      bootId: 22,
    );
    addTearDown(tracker.dispose);

    final snapshot = await tracker.getSnapshot();

    expect(snapshot.status, RunningSnapshotStatus.interrupted);
    expect(snapshot.durationMs, 120000);
    expect((await repository.getSession())?.isInterrupted, isTrue);
  });

  test('session from the same process keeps running despite large uptime',
      () async {
    final db = await openTestDatabase();
    final repository = RunningSessionRepository(db);
    expect(
      (await repository.start(DateUtils.nowTimestamp(), 600000, 11, 100))
          .isSuccess,
      isTrue,
    );
    final source = _FakeStepSource()
      ..raw = 100
      ..elapsedMs = 900000;
    final tracker = LocalRunningTracker(
      repository: repository,
      stepSource: source,
      bootId: 11,
    );
    addTearDown(tracker.dispose);

    final snapshot = await tracker.getSnapshot();

    expect(snapshot.status, RunningSnapshotStatus.running);
    expect(snapshot.durationMs, 300000);
  });

  test('midnight pedometer reset still credits steps to the run', () async {
    final db = await openTestDatabase();
    final repository = RunningSessionRepository(db);
    final yesterday = DateUtils.formatIso(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    expect(
      (await repository.start('${yesterday}T23:55:00', 1000, 33, 500))
          .isSuccess,
      isTrue,
    );
    final source = _FakeStepSource()
      ..raw = 500
      ..elapsedMs = 1000;
    final tracker = LocalRunningTracker(
      repository: repository,
      stepSource: source,
      bootId: 33,
      tickInterval: const Duration(milliseconds: 10),
    );
    addTearDown(tracker.dispose);
    expect((await tracker.resumeRun()).isSuccess, isTrue);

    Future<void> waitForSteps(int expected) async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (DateTime.now().isBefore(deadline)) {
        final session = await repository.getSession();
        if (session?.stepCount == expected) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('stepCount did not reach $expected');
    }

    source.raw = 520;
    await waitForSteps(20);
    source.raw = 30;
    await waitForSteps(50);
    source.raw = 45;
    await waitForSteps(65);
  });

  test('environment source updates facts and skips sensor baseline', () async {
    final db = await openTestDatabase();
    final repository = RunningSessionRepository(db);
    final tracker = LocalRunningTracker(
      repository: repository,
      stepSource: _FakeStepSource()
        ..raw = 10
        ..elapsedMs = 1000,
      environmentSource: () async => const RunningEnvironment(
        sensorAvailable: false,
        activityPermissionGranted: false,
        notificationsAllowed: true,
      ),
    );
    addTearDown(tracker.dispose);

    final env = await tracker.environment();
    expect(env.sensorAvailable, isFalse);
    expect(env.activityPermissionGranted, isFalse);
    expect((await tracker.startRun()).isSuccess, isTrue);

    final session = await repository.getSession();
    expect(session?.startRawSteps, isNull);
    expect((await tracker.getSnapshot()).stepCount, isNull);
  });
}
