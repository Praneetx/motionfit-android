import 'dart:async';

import 'package:flutter/services.dart';

import '../core/utils/result.dart';
import '../features/running/domain/running_session_controller.dart';
import 'native_protocol.dart';
import 'platform_services.dart';

/// Android Running tracker backed by the foreground service over the shared
/// platform channel.
class NativeRunningTracker implements RunningTracker {
  NativeRunningTracker({required this.channel, required this.snapshots});

  final MethodChannel channel;
  final Stream<RunningSnapshot> snapshots;

  Future<OperationResult> _command(String method) async {
    try {
      final raw = await channel.invokeMethod<Map<Object?, Object?>>(method);
      if (raw == null) {
        return OperationResult.error(null);
      }
      final map = Map<String, dynamic>.from(raw);
      final ok = readBool(map['ok']);
      final message = map['message'] is String
          ? map['message'] as String
          : null;
      return ok ? OperationResult.ok(message) : OperationResult.error(message);
    } catch (_) {
      return OperationResult.error(null);
    }
  }

  Future<RunningSnapshot> _snapshot(String method) async {
    final raw = await channel.invokeMethod<Map<Object?, Object?>>(method);
    if (raw == null) {
      throw StateError('No running snapshot returned.');
    }
    return parseRunningSnapshot(Map<String, dynamic>.from(raw));
  }

  @override
  Future<RunningSnapshot> getSnapshot() => _snapshot('runningGetSnapshot');

  @override
  Stream<RunningSnapshot> watchSnapshots() => snapshots;

  @override
  Future<RunningEnvironment> environment() async {
    final raw = await channel.invokeMethod<Map<Object?, Object?>>(
      'runningEnvironment',
    );
    if (raw == null) {
      throw StateError('No running environment returned.');
    }
    return parseRunningEnvironment(Map<String, dynamic>.from(raw));
  }

  @override
  Future<OperationResult> startRun() => _command('runningStart');

  @override
  Future<OperationResult> pauseRun() => _command('runningPause');

  @override
  Future<OperationResult> resumeRun() => _command('runningResume');

  @override
  Future<OperationResult> discardRun() => _command('runningDiscard');

  @override
  Future<RunningFinishResult> finishRun() async {
    try {
      final raw = await channel.invokeMethod<Map<Object?, Object?>>(
        'runningFinish',
      );
      if (raw == null) {
        return const RunningFinishResult(ok: false);
      }
      final map = Map<String, dynamic>.from(raw);
      return RunningFinishResult(
        ok: readBool(map['ok']),
        message: map['message'] is String ? map['message'] as String : null,
        durationMs: readInt(map['durationMs']),
        stepCount: readNullableInt(map['stepCount']),
      );
    } catch (_) {
      return const RunningFinishResult(ok: false);
    }
  }

  @override
  Future<RunningSnapshot> requestFinishSnapshot() =>
      _snapshot('runningRequestFinishSnapshot');

  @override
  Future<void> refresh() async {
    try {
      await channel.invokeMethod<Object?>('runningRefresh');
    } catch (_) {
      // The next snapshot read retries.
    }
  }
}

/// iOS Running step source: cumulative steps today from CMPedometer while the
/// app is open, paired with a monotonic in-process clock.
class PedometerStepSource implements StepCounterSource {
  PedometerStepSource(this.channel) : _stopwatch = Stopwatch()..start();

  final MethodChannel channel;
  final Stopwatch _stopwatch;

  @override
  Future<int?> readRawSteps() async {
    try {
      return await channel.invokeMethod<int>('pedometerStepsToday');
    } catch (_) {
      return null;
    }
  }

  @override
  int elapsedNowMs() => _stopwatch.elapsedMilliseconds;
}
