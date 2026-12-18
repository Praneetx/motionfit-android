import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/utils/date_utils.dart';
import 'package:motionfit/features/running/domain/running_session_controller.dart';
import 'package:motionfit/features/settings/data/settings_repository.dart';
import 'package:motionfit/features/settings/domain/tracking_mode_resolver.dart';
import 'package:motionfit/features/steps/data/steps_repository.dart';
import 'package:motionfit/platform/native_platform_services.dart';
import 'package:motionfit/platform/native_protocol.dart';
import 'package:motionfit/platform/native_running_tracker.dart';
import 'package:motionfit/platform/platform_services.dart';

import '../support/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('native protocol parsing', () {
    test('parses tracking status enum names', () {
      final info = parseTrackingStatus(<String, dynamic>{
        'mode': 'appOpenOnly',
        'sensorAvailable': true,
        'activityPermissionGranted': true,
        'notificationsAllowed': false,
        'lastStartResult': 'rejected',
      });
      expect(info.mode, TrackingMode.appOpenOnly);
      expect(info.sensorAvailable, isTrue);
      expect(info.activityPermissionGranted, isTrue);
      expect(info.notificationsAllowed, isFalse);
      expect(info.lastStartResult, TrackingStartResult.rejected);
    });

    test('parses running snapshot fields including nullable values', () {
      final snapshot = parseRunningSnapshot(<String, dynamic>{
        'status': 'running',
        'durationMs': 12500,
        'stepCount': 42,
        'cadence': 3,
        'sensorAvailable': true,
        'foregroundTracking': true,
        'notificationsAllowed': true,
        'startedAt': '2026-12-14T08:30:00',
      });
      expect(snapshot.status, RunningSnapshotStatus.running);
      expect(snapshot.durationMs, 12500);
      expect(snapshot.stepCount, 42);
      expect(snapshot.cadence, 3);
      expect(snapshot.startedAt, '2026-12-14T08:30:00');

      final empty = parseRunningSnapshot(<String, dynamic>{
        'status': 'ready',
        'durationMs': 0,
        'stepCount': null,
        'cadence': null,
        'sensorAvailable': false,
        'foregroundTracking': false,
        'notificationsAllowed': false,
        'startedAt': null,
      });
      expect(empty.status, RunningSnapshotStatus.ready);
      expect(empty.stepCount, isNull);
      expect(empty.cadence, isNull);
      expect(empty.startedAt, isNull);
    });

    test('unknown enum values fall back safely', () {
      expect(parseTrackingMode('future'), TrackingMode.off);
      expect(parseTrackingStartResult(null), TrackingStartResult.notAttempted);
      expect(parseRunningStatus('mystery'), RunningSnapshotStatus.ready);
    });
  });

  group('native running tracker', () {
    const channel = MethodChannel('motionfit.test/running');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('forwards commands and parses finish result', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            calls.add(call);
            return switch (call.method) {
              'runningStart' ||
              'runningPause' ||
              'runningResume' ||
              'runningDiscard' => <String, dynamic>{
                'ok': true,
                'message': null,
              },
              'runningFinish' => <String, dynamic>{
                'ok': true,
                'durationMs': 62000,
                'stepCount': 123,
              },
              _ => null,
            };
          });
      final tracker = NativeRunningTracker(
        channel: channel,
        snapshots: const Stream<RunningSnapshot>.empty(),
      );
      expect((await tracker.startRun()).isSuccess, isTrue);
      expect((await tracker.pauseRun()).isSuccess, isTrue);
      expect((await tracker.resumeRun()).isSuccess, isTrue);
      expect((await tracker.discardRun()).isSuccess, isTrue);
      final finish = await tracker.finishRun();
      expect(finish.ok, isTrue);
      expect(finish.durationMs, 62000);
      expect(finish.stepCount, 123);
      expect(calls.map((MethodCall call) => call.method).toList(), <String>[
        'runningStart',
        'runningPause',
        'runningResume',
        'runningDiscard',
        'runningFinish',
      ]);
    });

    test('preserves failure messages from the service', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            if (call.method == 'runningStart') {
              return <String, dynamic>{
                'ok': false,
                'message': 'A run is already in progress.',
              };
            }
            if (call.method == 'runningFinish') {
              return <String, dynamic>{
                'ok': false,
                'message': 'Could not save the run. Please try again.',
                'durationMs': 0,
              };
            }
            return null;
          });
      final tracker = NativeRunningTracker(
        channel: channel,
        snapshots: const Stream<RunningSnapshot>.empty(),
      );
      final start = await tracker.startRun();
      expect(start.isSuccess, isFalse);
      expect(start.message, 'A run is already in progress.');
      final finish = await tracker.finishRun();
      expect(finish.ok, isFalse);
      expect(finish.message, 'Could not save the run. Please try again.');
    });
  });

  group('native platform services', () {
    const channel = MethodChannel('motionfit.test/platform');
    const events = EventChannel('motionfit.test/events');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('reads Android tracking status from the channel', () async {
      final db = await openTestDatabase();
      addTearDown(db.close);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            if (call.method == 'getTrackingStatus') {
              return <String, dynamic>{
                'mode': 'active',
                'sensorAvailable': true,
                'activityPermissionGranted': true,
                'notificationsAllowed': true,
                'lastStartResult': 'started',
              };
            }
            return null;
          });
      final services = NativePlatformServices(
        settingsRepository: SettingsRepository(db.appSettingsDao),
        stepsRepository: StepsRepository(db, db.dailyStepsDao),
        isIos: false,
        channel: channel,
        eventChannel: events,
      );
      addTearDown(services.dispose);
      final info = await services.trackingStatus();
      expect(info.mode, TrackingMode.active);
      expect(info.sensorAvailable, isTrue);
      expect(info.activityPermissionGranted, isTrue);
      expect(info.notificationsAllowed, isTrue);
      expect(info.lastStartResult, TrackingStartResult.started);
    });

    test('iOS resolves mode locally as app-open-only', () async {
      final db = await openTestDatabase();
      addTearDown(db.close);
      final settings = SettingsRepository(db.appSettingsDao);
      await settings.setAutoStepsEnabled(true);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            if (call.method == 'getTrackingStatus') {
              return <String, dynamic>{
                'mode': 'off',
                'sensorAvailable': true,
                'activityPermissionGranted': true,
                'notificationsAllowed': true,
                'lastStartResult': 'notAttempted',
              };
            }
            return null;
          });
      final services = NativePlatformServices(
        settingsRepository: settings,
        stepsRepository: StepsRepository(db, db.dailyStepsDao),
        isIos: true,
        channel: channel,
        eventChannel: events,
      );
      addTearDown(services.dispose);
      final info = await services.trackingStatus();
      expect(info.mode, TrackingMode.appOpenOnly);
      expect(info.lastStartResult, TrackingStartResult.notAttempted);
    });

    test('iOS refresh syncs today pedometer steps into the database', () async {
      final db = await openTestDatabase();
      addTearDown(db.close);
      final settings = SettingsRepository(db.appSettingsDao);
      await settings.setAutoStepsEnabled(true);
      final steps = StepsRepository(db, db.dailyStepsDao);
      var raw = 1000;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            if (call.method == 'pedometerStepsToday') {
              return raw;
            }
            return null;
          });
      final services = NativePlatformServices(
        settingsRepository: settings,
        stepsRepository: steps,
        isIos: true,
        channel: channel,
        eventChannel: events,
      );
      addTearDown(services.dispose);
      final today = DateUtils.todayIso();

      await services.refreshTracking();
      expect((await steps.getForDate(today))?.steps, 0);
      raw = 1500;
      await services.refreshTracking();
      final result = await steps.getForDate(today);
      expect(result?.steps, 500);
      expect(result?.lastRawSensor, 1500);
    });

    test('events expose navigation, steps and running streams', () async {
      final db = await openTestDatabase();
      addTearDown(db.close);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        MethodChannel(events.name),
        (MethodCall call) async => null,
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          MethodChannel(events.name),
          null,
        ),
      );
      final services = NativePlatformServices(
        settingsRepository: SettingsRepository(db.appSettingsDao),
        stepsRepository: StepsRepository(db, db.dailyStepsDao),
        isIos: false,
        channel: channel,
        eventChannel: events,
      );
      addTearDown(services.dispose);
      const codec = StandardMethodCodec();
      Future<void> emit(Map<String, dynamic> event) async {
        await messenger.handlePlatformMessage(
          events.name,
          codec.encodeSuccessEnvelope(event),
          (ByteData? _) {},
        );
      }

      final launchFuture = services.launchRequests.first;
      await Future<void>.delayed(Duration.zero);
      await emit(<String, dynamic>{
        'type': 'navigation',
        'target': 'run',
        'confirmStop': true,
        'workoutId': 7,
      });
      final launch = await launchFuture;
      expect(launch.target, LaunchTarget.run);
      expect(launch.confirmStop, isTrue);
      expect(launch.workoutId, 7);

      final stepsFuture = services.stepsChanges.first;
      await Future<void>.delayed(Duration.zero);
      await emit(<String, dynamic>{'type': 'steps'});
      await stepsFuture;

      final runningFuture = services.runningSnapshots.first;
      await Future<void>.delayed(Duration.zero);
      await emit(<String, dynamic>{
        'type': 'running',
        'snapshot': <String, dynamic>{
          'status': 'paused',
          'durationMs': 5000,
          'stepCount': 12,
          'cadence': null,
          'sensorAvailable': true,
          'foregroundTracking': true,
          'notificationsAllowed': true,
          'startedAt': null,
        },
      });
      final snapshot = await runningFuture;
      expect(snapshot.status, RunningSnapshotStatus.paused);
      expect(snapshot.stepCount, 12);
    });
  });
}
