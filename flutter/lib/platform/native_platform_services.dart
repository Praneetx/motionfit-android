import 'dart:async';

import 'package:flutter/services.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/result.dart';
import '../features/running/domain/running_session_controller.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/domain/tracking_mode_resolver.dart';
import '../features/steps/data/steps_repository.dart';
import 'native_protocol.dart';
import 'platform_services.dart';

/// Platform channel implementation shared by Android and iOS.
///
/// Android answers every method natively through the foreground tracking
/// service and SQLite store. iOS answers the platform capabilities natively and
/// resolves the tracking mode locally against the shared settings table
/// (app-open-only step counting; see DECISIONS D15/D16).
class NativePlatformServices implements PlatformServices {
  NativePlatformServices({
    required this.settingsRepository,
    required this.stepsRepository,
    required this.isIos,
    MethodChannel? channel,
    EventChannel? eventChannel,
  }) : channel = channel ?? motionfitPlatformChannel,
       _eventChannel = eventChannel ?? motionfitEventChannel {
    _events = StreamController<Map<String, dynamic>>.broadcast(
      onListen: _subscribeEvents,
      onCancel: _unsubscribeEvents,
    );
    if (isIos) {
      _iosStepTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        unawaited(_syncIosSteps());
      });
    }
  }

  final SettingsRepository settingsRepository;
  final StepsRepository stepsRepository;
  final bool isIos;
  final MethodChannel channel;
  final EventChannel _eventChannel;
  late final StreamController<Map<String, dynamic>> _events;
  StreamSubscription<dynamic>? _eventSubscription;
  Timer? _iosStepTimer;
  bool _iosStepSyncInFlight = false;
  String? _lastAppliedStepsDate;
  int? _lastAppliedStepsCheckpoint;

  void dispose() {
    _iosStepTimer?.cancel();
    _iosStepTimer = null;
    unawaited(_eventSubscription?.cancel());
    _eventSubscription = null;
    unawaited(_events.close());
  }

  /// Records today's steps from CMPedometer while iOS is in the foreground.
  /// iOS has no background step service, so app-open counting happens here.
  Future<void> _syncIosSteps() async {
    if (!isIos || _iosStepSyncInFlight || _events.isClosed) {
      return;
    }
    _iosStepSyncInFlight = true;
    try {
      final autoEnabled = await settingsRepository.isAutoStepsEnabled();
      if (!autoEnabled) {
        return;
      }
      final raw = await _invoke<int>('pedometerStepsToday');
      if (raw == null || raw < 0) {
        return;
      }
      final date = DateUtils.todayIso();
      final lastDate = _lastAppliedStepsDate;
      final lastCheckpoint = _lastAppliedStepsCheckpoint;
      final result =
          lastDate != null &&
              lastCheckpoint != null &&
              date.compareTo(lastDate) > 0
          ? await stepsRepository.applyContinuousSensorReading(
              date,
              raw,
              lastDate,
              lastCheckpoint,
            )
          : await stepsRepository.applySensorReading(date, raw);
      if (!result.isSuccess) {
        return;
      }
      _lastAppliedStepsDate = date;
      _lastAppliedStepsCheckpoint = raw;
      if (!_events.isClosed) {
        _events.add(<String, dynamic>{'type': 'steps'});
      }
    } catch (_) {
      // The next poll retries.
    } finally {
      _iosStepSyncInFlight = false;
    }
  }

  void _subscribeEvents() {
    if (_eventSubscription != null) {
      return;
    }
    _eventSubscription = _eventChannel
        .receiveBroadcastStream()
        .listen(_onEvent, onError: (Object _) {});
  }

  void _unsubscribeEvents() {
    final subscription = _eventSubscription;
    _eventSubscription = null;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }
  }

  void _onEvent(dynamic raw) {
    if (raw is Map && !_events.isClosed) {
      _events.add(Map<String, dynamic>.from(raw));
    }
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _invokeMap(
    String method, [
    Object? arguments,
  ]) async {
    final raw = await _invoke<Map<Object?, Object?>>(method, arguments);
    return raw == null ? null : Map<String, dynamic>.from(raw);
  }

  @override
  Future<TrackingStatusInfo> trackingStatus() async {
    final map = await _invokeMap('getTrackingStatus');
    if (map == null) {
      return const TrackingStatusInfo(
        mode: TrackingMode.off,
        sensorAvailable: false,
        activityPermissionGranted: false,
        notificationsAllowed: false,
        lastStartResult: TrackingStartResult.notAttempted,
      );
    }
    final info = parseTrackingStatus(map);
    if (!isIos) {
      return info;
    }
    final autoEnabled = await settingsRepository.isAutoStepsEnabled();
    await _syncIosSteps();
    final lastStart = TrackingStartResult.notAttempted;
    final mode = TrackingModeResolver.resolve(
      autoStepsEnabled: autoEnabled,
      sensorAvailable: info.sensorAvailable,
      activityPermissionGranted: info.activityPermissionGranted,
      notificationsAllowed: info.notificationsAllowed,
      startResult: lastStart,
    );
    return TrackingStatusInfo(
      mode: mode,
      sensorAvailable: info.sensorAvailable,
      activityPermissionGranted: info.activityPermissionGranted,
      notificationsAllowed: info.notificationsAllowed,
      lastStartResult: lastStart,
    );
  }

  @override
  Future<bool> notificationsEnabled() async {
    return await _invoke<bool>('notificationsEnabled') ?? false;
  }

  @override
  Stream<void> trackingStatusChanges() {
    return _events.stream
        .where((Map<String, dynamic> event) => event['type'] == 'tracking')
        .map<void>((Map<String, dynamic> _) {});
  }

  @override
  Stream<void> get stepsChanges {
    return _events.stream
        .where((Map<String, dynamic> event) => event['type'] == 'steps')
        .map<void>((Map<String, dynamic> _) {});
  }

  @override
  Stream<LaunchRequest> get launchRequests {
    return _events.stream
        .where(
          (Map<String, dynamic> event) => event['type'] == 'navigation',
        )
        .map<LaunchRequest>(_parseLaunchRequest);
  }

  Stream<RunningSnapshot> get runningSnapshots {
    return _events.stream
        .where(
          (Map<String, dynamic> event) =>
              event['type'] == 'running' && event['snapshot'] is Map,
        )
        .map<RunningSnapshot>(
          (Map<String, dynamic> event) => parseRunningSnapshot(
            Map<String, dynamic>.from(event['snapshot'] as Map),
          ),
        );
  }

  LaunchRequest _parseLaunchRequest(Map<String, dynamic> event) {
    final target = switch (event['target']) {
      'run' => LaunchTarget.run,
      'workouts' => LaunchTarget.workouts,
      'progress' => LaunchTarget.progress,
      _ => LaunchTarget.workout,
    };
    return LaunchRequest(
      target: target,
      confirmStop: readBool(event['confirmStop']),
      workoutId: readNullableInt(event['workoutId']),
    );
  }

  @override
  Future<void> refreshTracking() async {
    if (isIos) {
      await _syncIosSteps();
      return;
    }
    await _invoke<Object?>('refreshTracking');
  }

  @override
  Future<void> stopTracking() async {
    await _invoke<Object?>('stopTracking');
  }

  @override
  Future<void> stopForDataReset() async {
    await _invoke<Object?>('stopForDataReset');
  }

  @override
  Future<OperationResult> calibrateSteps(String dateIso, int total) async {
    if (isIos) {
      return stepsRepository.calibrate(dateIso, total, null);
    }
    final map = await _invokeMap('calibrateSteps', <String, Object?>{
      'dateIso': dateIso,
      'total': total,
    });
    if (map == null) {
      return OperationResult.error(null);
    }
    final ok = readBool(map['ok']);
    final message = map['message'] is String ? map['message'] as String : null;
    return ok ? OperationResult.ok(message) : OperationResult.error(message);
  }

  @override
  Future<TrackingPermissionResult> requestTrackingPermissions() async {
    final value = await _invoke<String>('requestTrackingPermissions');
    return value == 'granted'
        ? TrackingPermissionResult.granted
        : TrackingPermissionResult.denied;
  }

  @override
  Future<bool> requestOrOpenActivityPermission() async {
    return await _invoke<bool>('requestOrOpenActivityPermission') ?? false;
  }

  @override
  Future<bool> openNotificationSettings() async {
    return await _invoke<bool>('openNotificationSettings') ?? false;
  }

  @override
  Future<bool> openBatterySettings() async {
    if (isIos) {
      return false;
    }
    return await _invoke<bool>('openBatterySettings') ?? false;
  }

  @override
  Future<bool> requestNotificationPermission() async {
    return await _invoke<bool>('requestNotificationPermission') ?? false;
  }

  @override
  Future<void> scheduleReminder(int hour, int minute) async {
    await _invoke<Object?>('scheduleReminder', <String, Object?>{
      'hour': hour,
      'minute': minute,
    });
  }

  @override
  Future<void> cancelReminder() async {
    await _invoke<Object?>('cancelReminder');
  }

  @override
  Future<bool> showTestNotification() async {
    return await _invoke<bool>('showTestNotification') ?? false;
  }

  @override
  Future<void> setKeepScreenOn(bool enabled) async {
    await _invoke<Object?>('setKeepScreenOn', <String, Object?>{
      'enabled': enabled,
    });
  }
}
