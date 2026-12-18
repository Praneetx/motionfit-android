import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/providers.dart';
import '../../../core/resume_listener.dart';
import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/toast.dart';
import '../../../core/utils/format_utils.dart';
import '../../../platform/platform_services.dart';
import '../../../shared/navigation/nav_return_notifier.dart';
import '../../../shared/navigation/top_destination.dart';
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_switch_row.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/domain/tracking_mode_resolver.dart';
import 'settings_controller.dart';

typedef _SettingsTrackingUi = ({
  String label,
  String detail,
  Color tone,
  bool showAllowActivity,
  bool showAllowNotifications,
});

_SettingsTrackingUi _resolveTrackingUi(
  TrackingStatusInfo info,
  bool autoEnabled,
) {
  final String label;
  final String detail;
  final Color tone;
  switch (info.mode) {
    case TrackingMode.active:
      label = AppStrings.trackingStatusActive;
      detail = AppStrings.settingsAutoActiveDetail;
      tone = WiseColors.positive;
    case TrackingMode.appOpenOnly:
      label = AppStrings.trackingStatusAppOpenOnly;
      tone = WiseColors.warning;
      if (!info.notificationsAllowed) {
        detail = AppStrings.settingsAutoAppOpenNotifications;
      } else if (info.lastStartResult == TrackingStartResult.rejected) {
        detail = AppStrings.settingsAutoAppOpenFallback;
      } else {
        detail = AppStrings.settingsAutoAppOpenStarting;
      }
    case TrackingMode.unavailable:
      label = AppStrings.trackingStatusUnavailable;
      tone = WiseColors.negative;
      if (!info.sensorAvailable) {
        detail = AppStrings.settingsAutoUnavailableSensor;
      } else if (!info.activityPermissionGranted) {
        detail = AppStrings.settingsAutoUnavailableActivity;
      } else {
        detail = AppStrings.settingsAutoUnavailableService;
      }
    case TrackingMode.off:
      label = AppStrings.trackingStatusOff;
      detail = AppStrings.settingsAutoOffDetail;
      tone = WiseColors.textSecondary;
  }
  return (
    label: label,
    detail: detail,
    tone: tone,
    showAllowActivity:
        autoEnabled && info.sensorAvailable && !info.activityPermissionGranted,
    showAllowNotifications:
        autoEnabled && info.sensorAvailable && !info.notificationsAllowed,
  );
}

const TrackingStatusInfo _defaultStatus = TrackingStatusInfo(
  mode: TrackingMode.off,
  sensorAvailable: false,
  activityPermissionGranted: false,
  notificationsAllowed: false,
  lastStartResult: TrackingStartResult.notAttempted,
);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onEditGoals,
    required this.onSelectTab,
  });

  final VoidCallback onEditGoals;
  final ValueChanged<TopDestination> onSelectTab;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  TrackingStatusInfo? _status;
  bool _notificationsBlocked = false;
  bool _clearDialogOpen = false;
  bool _started = false;
  late final NavReturnNotifier _navReturn;
  StreamSubscription<void>? _statusSubscription;

  PlatformServices get _platform => ref.read(platformServicesProvider);

  @override
  void initState() {
    super.initState();
    _navReturn = ref.read(navReturnProvider);
    _navReturn.addListener(_onReturned);
    _statusSubscription = ref
        .read(platformServicesProvider)
        .trackingStatusChanges()
        .listen((_) => unawaited(_refreshStatus()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _started = true;
      unawaited(_reloadAll());
    });
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _navReturn.removeListener(_onReturned);
    super.dispose();
  }

  void _onReturned() {
    if (_started && mounted) {
      unawaited(_reloadAll());
    }
  }

  void _onResume() {
    if (_started) {
      unawaited(_reloadAll());
    }
  }

  Future<void> _reloadAll() async {
    unawaited(ref.read(settingsControllerProvider.notifier).load());
    unawaited(_platform.refreshTracking());
    await Future.wait<void>(<Future<void>>[
      _refreshStatus(),
      _refreshNotifications(),
    ]);
  }

  Future<void> _refreshStatus() async {
    final info = await _platform.trackingStatus();
    if (!mounted) {
      return;
    }
    setState(() => _status = info);
  }

  Future<void> _refreshNotifications() async {
    final enabled = await _platform.notificationsEnabled();
    if (!mounted) {
      return;
    }
    setState(() => _notificationsBlocked = !enabled);
  }

  Future<void> _persistReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    final result = await controller.saveReminder(enabled, hour, minute);
    if (!mounted) {
      return;
    }
    if (!result.isSuccess) {
      showToast(context, AppStrings.settingsReminderSaveFailed, long: true);
      unawaited(controller.load());
      return;
    }
    if (enabled) {
      await _platform.scheduleReminder(hour, minute);
      final granted = await _platform.requestNotificationPermission();
      if (!mounted) {
        return;
      }
      unawaited(_refreshNotifications());
      if (granted) {
        showToast(context, AppStrings.settingsReminderSaved);
      } else {
        showToast(context, AppStrings.settingsNotificationsBlocked, long: true);
      }
    } else {
      await _platform.cancelReminder();
      if (!mounted) {
        return;
      }
      unawaited(_refreshNotifications());
      showToast(context, AppStrings.settingsReminderSaved);
    }
  }

  Future<void> _onReminderChange(bool enabled) async {
    final current = ref.read(settingsControllerProvider).settings;
    if (current == null) {
      return;
    }
    await _persistReminder(
      enabled: enabled,
      hour: current.reminderHour,
      minute: current.reminderMinute,
    );
  }

  Future<void> _showTimePicker() async {
    final current = ref.read(settingsControllerProvider).settings;
    if (current == null) {
      return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.reminderHour,
        minute: current.reminderMinute,
      ),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !mounted) {
      return;
    }
    await _persistReminder(
      enabled: current.isReminderEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
  }

  Future<void> _onAutoStepsChange(bool enabled) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    final result = await controller.setAutoStepsEnabled(enabled);
    if (!mounted) {
      return;
    }
    if (!result.isSuccess) {
      showToast(context, AppStrings.settingsAutoSaveFailed, long: true);
      unawaited(controller.load());
      return;
    }
    if (enabled) {
      final info = await _platform.trackingStatus();
      var permissionDenied = false;
      if (info.sensorAvailable) {
        final permission = await _platform.requestTrackingPermissions();
        permissionDenied = permission == TrackingPermissionResult.denied;
      }
      await _platform.refreshTracking();
      await Future.wait<void>(<Future<void>>[
        _refreshStatus(),
        _refreshNotifications(),
      ]);
      if (!mounted) {
        return;
      }
      if (permissionDenied) {
        showToast(context, AppStrings.settingsAutoPermissionDenied, long: true);
      } else {
        showToast(context, AppStrings.settingsAutoEnabled);
      }
    } else {
      await _platform.stopTracking();
      await _refreshStatus();
      if (!mounted) {
        return;
      }
      showToast(context, AppStrings.settingsAutoDisabled);
    }
  }

  Future<void> _sendTestNotification() async {
    final shown = await _platform.showTestNotification();
    if (!mounted) {
      return;
    }
    if (shown) {
      showToast(context, AppStrings.notificationTestTitle);
    } else {
      showToast(context, AppStrings.settingsNotificationsBlocked, long: true);
    }
  }

  Future<void> _onAllowActivity() async {
    await _platform.requestOrOpenActivityPermission();
    if (!mounted) {
      return;
    }
    unawaited(_refreshStatus());
  }

  Future<void> _onAllowNotifications() async {
    final opened = await _platform.openNotificationSettings();
    if (!mounted) {
      return;
    }
    if (!opened) {
      showToast(
        context,
        AppStrings.settingsAutoSettingsUnavailable,
        long: true,
      );
      return;
    }
    unawaited(_refreshNotifications());
  }

  Future<void> _onBatterySettings() async {
    final opened = await _platform.openBatterySettings();
    if (!opened && mounted) {
      showToast(
        context,
        AppStrings.settingsAutoSettingsUnavailable,
        long: true,
      );
    }
  }

  Future<void> _confirmClearData() async {
    final controller = ref.read(settingsControllerProvider.notifier);
    await _platform.stopForDataReset();
    final result = await controller.clearAllData();
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      await _platform.cancelReminder();
      if (!mounted) {
        return;
      }
      unawaited(_refreshStatus());
      unawaited(_refreshNotifications());
      showToast(context, AppStrings.settingsCleared, long: true);
    } else {
      showToast(
        context,
        result.message ?? AppStrings.settingsClearFailed,
        long: true,
      );
    }
  }

  Future<void> _openClearDialog() async {
    if (_clearDialogOpen) {
      return;
    }
    _clearDialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.settingsClearTitle),
        content: const Text(AppStrings.settingsClearMessage),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('settings_clear_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.textSecondary,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const ValueKey<String>('settings_clear_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.negative,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.settingsClearConfirm),
          ),
        ],
      ),
    );
    _clearDialogOpen = false;
    if (confirmed == true && mounted) {
      await _confirmClearData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsControllerProvider);
    final settings = state.settings ?? const AppSettings();
    final tracking = _resolveTrackingUi(
      _status ?? _defaultStatus,
      settings.isAutoStepsEnabled,
    );
    final versionLabel = AppStrings.settingsVersionFormat(
      AppStrings.appVersion,
    );
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ResumeListener(
      onResume: _onResume,
      child: Scaffold(
        backgroundColor: WiseColors.bg,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: <Widget>[
              const Positioned.fill(child: WiseGlassBackdrop()),
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: wiseScreenPadding(
                    context,
                    top: WiseDimens.spaceLg,
                    bottom: WiseDimens.navContentPadding + bottomInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: const Text(
                          AppStrings.titleSettings,
                          key: ValueKey<String>('settings_title'),
                          style: WiseType.screenTitle,
                        ),
                      ),
                      const SizedBox(height: WiseDimens.spaceLg),
                      _GoalsCard(onEditGoals: widget.onEditGoals),
                      const SizedBox(height: WiseDimens.spaceMd),
                      _AutoStepsCard(
                        enabled: settings.isAutoStepsEnabled,
                        status: tracking,
                        showBattery:
                            Theme.of(context).platform != TargetPlatform.iOS,
                        onToggle: _onAutoStepsChange,
                        onAllowActivity: _onAllowActivity,
                        onAllowNotifications: _onAllowNotifications,
                        onBatterySettings: _onBatterySettings,
                      ),
                      const SizedBox(height: WiseDimens.spaceMd),
                      _ReminderCard(
                        enabled: settings.isReminderEnabled,
                        timeText: FormatUtils.timeText(
                          settings.reminderHour,
                          settings.reminderMinute,
                        ),
                        notificationsBlocked: _notificationsBlocked,
                        onToggle: _onReminderChange,
                        onChangeTime: _showTimePicker,
                        onTestNotification: _sendTestNotification,
                      ),
                      const SizedBox(height: WiseDimens.spaceMd),
                      _DataCard(onClearData: _openClearDialog),
                      const SizedBox(height: WiseDimens.spaceXl),
                      const Text(
                        AppStrings.settingsStays,
                        style: WiseType.caption,
                        textAlign: TextAlign.center,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                        child: Text(
                          versionLabel,
                          key: const ValueKey<String>('settings_version'),
                          style: WiseType.caption,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: WiseDimens.navMarginSide,
                right: WiseDimens.navMarginSide,
                bottom: WiseDimens.navMarginBottom + bottomInset,
                child: FloatingNavBar(
                  selected: TopDestination.settings,
                  onSelect: widget.onSelectTab,
                  glass: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.onEditGoals});

  final VoidCallback onEditGoals;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.settingsGoalsSection,
            style: WiseType.sectionTitle,
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WiseSecondaryButton(
              key: const ValueKey<String>('settings_edit_goals'),
              text: AppStrings.settingsGoGoals,
              expand: true,
              onPressed: onEditGoals,
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoStepsCard extends StatelessWidget {
  const _AutoStepsCard({
    required this.enabled,
    required this.status,
    required this.showBattery,
    required this.onToggle,
    required this.onAllowActivity,
    required this.onAllowNotifications,
    required this.onBatterySettings,
  });

  final bool enabled;
  final _SettingsTrackingUi status;
  final bool showBattery;
  final ValueChanged<bool> onToggle;
  final VoidCallback onAllowActivity;
  final VoidCallback onAllowNotifications;
  final VoidCallback onBatterySettings;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WiseSwitchRow(
            label: AppStrings.settingsAutoSection,
            checked: enabled,
            onToggle: onToggle,
            toggleKey: const ValueKey<String>('settings_auto_toggle'),
            switchKey: const ValueKey<String>('settings_auto_switch'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                liveRegion: true,
                label: AppStrings.trackingStatusDescription(status.label),
                excludeSemantics: true,
                child: StatusPill(
                  label: status.label,
                  color: status.tone,
                  labelKey: const ValueKey<String>('settings_auto_status'),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(
              status.detail,
              key: const ValueKey<String>('settings_auto_detail'),
              style: WiseType.secondary,
            ),
          ),
          if (status.showAllowActivity)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
              child: WiseSecondaryButton(
                key: const ValueKey<String>('settings_allow_activity'),
                text: AppStrings.settingsAutoAllowActivity,
                expand: true,
                onPressed: onAllowActivity,
              ),
            ),
          if (status.showAllowNotifications)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
              child: WiseSecondaryButton(
                key: const ValueKey<String>('settings_allow_notifications'),
                text: AppStrings.settingsAutoAllowNotifications,
                expand: true,
                onPressed: onAllowNotifications,
              ),
            ),
          if (showBattery)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
              child: TextButton(
                key: const ValueKey<String>('settings_battery'),
                onPressed: onBatterySettings,
                style: TextButton.styleFrom(
                  foregroundColor: WiseColors.accent,
                  minimumSize: const Size.fromHeight(WiseDimens.touchMin),
                  padding: const EdgeInsets.symmetric(
                    vertical: WiseDimens.spaceMd,
                  ),
                ),
                child: Text(
                  AppStrings.settingsAutoBatterySettings,
                  style: WiseType.label.copyWith(color: WiseColors.accent),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(AppStrings.settingsAutoLimits, style: WiseType.caption),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.enabled,
    required this.timeText,
    required this.notificationsBlocked,
    required this.onToggle,
    required this.onChangeTime,
    required this.onTestNotification,
  });

  final bool enabled;
  final String timeText;
  final bool notificationsBlocked;
  final ValueChanged<bool> onToggle;
  final VoidCallback onChangeTime;
  final VoidCallback onTestNotification;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WiseSwitchRow(
            label: AppStrings.settingsRemindersSection,
            checked: enabled,
            onToggle: onToggle,
            toggleKey: const ValueKey<String>('settings_reminder_toggle'),
            switchKey: const ValueKey<String>('settings_reminder_switch'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  AppStrings.settingsReminderTime,
                  style: WiseType.overline,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                  child: Text(
                    timeText,
                    key: const ValueKey<String>('settings_reminder_time'),
                    style: WiseType.timer.copyWith(color: WiseColors.accent),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                  child: TextButton(
                    key: const ValueKey<String>('settings_change_time'),
                    onPressed: onChangeTime,
                    style: TextButton.styleFrom(
                      foregroundColor: WiseColors.accent,
                      minimumSize: const Size(
                        WiseDimens.touchMin,
                        WiseDimens.touchMin,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: WiseDimens.spaceSm,
                        vertical: WiseDimens.spaceMd,
                      ),
                    ),
                    child: Text(
                      AppStrings.settingsChangeTime,
                      style: WiseType.label.copyWith(color: WiseColors.accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (notificationsBlocked)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: WiseDimens.spaceMd,
                  vertical: WiseDimens.spaceSm,
                ),
                decoration: BoxDecoration(
                  color: WiseColors.negativeSoft,
                  borderRadius: BorderRadius.circular(WiseDimens.radiusMd),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.notifications_off_outlined,
                      size: 16,
                      color: WiseColors.negative,
                    ),
                    const SizedBox(width: WiseDimens.spaceSm),
                    Expanded(
                      child: Text(
                        AppStrings.settingsNotificationsBlocked,
                        key: const ValueKey<String>(
                          'settings_notifications_blocked',
                        ),
                        style: WiseType.caption.copyWith(
                          color: WiseColors.negative,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WiseSecondaryButton(
              key: const ValueKey<String>('settings_test_notification'),
              text: AppStrings.settingsTestNotification,
              expand: true,
              onPressed: onTestNotification,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(
              AppStrings.settingsReminderTestHint,
              style: WiseType.caption,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(
              AppStrings.settingsPermissionCaption,
              style: WiseType.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.onClearData});

  final VoidCallback onClearData;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.settingsDataSection,
            style: WiseType.sectionTitle,
          ),
          const Padding(
            padding: EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(
              AppStrings.settingsClearSubtitle,
              style: WiseType.caption,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WiseDestructiveButton(
              key: const ValueKey<String>('settings_clear_data'),
              text: AppStrings.settingsClearData,
              expand: true,
              onPressed: onClearData,
            ),
          ),
        ],
      ),
    );
  }
}
