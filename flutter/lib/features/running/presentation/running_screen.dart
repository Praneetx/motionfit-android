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
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_motion.dart';
import '../domain/running_session_controller.dart';
import 'running_controller.dart';
import 'running_state.dart';

/// Run route. Focused task: no floating navigation, and leaving it never stops
/// the run. The tracker owns the clock and durable session; this screen
/// renders Ready, Running, Paused, Interrupted, Finishing, Saved and Error.
class RunningScreen extends ConsumerStatefulWidget {
  const RunningScreen({
    super.key,
    required this.confirmStop,
    required this.onClose,
  });

  final bool confirmStop;
  final VoidCallback onClose;

  @override
  ConsumerState<RunningScreen> createState() => _RunningScreenState();
}

class _RunningScreenState extends ConsumerState<RunningScreen> {
  RunningSnapshotStatus? _previousStatus;
  bool _keepScreenOn = false;
  bool _dialogOpen = false;
  late final RunningController _controller;
  late final PlatformServices _platform;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(runningControllerProvider.notifier);
    _platform = ref.read(platformServicesProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_controller.start());
      if (widget.confirmStop) {
        unawaited(_controller.requestStopWhenConnected());
      }
    });
  }

  @override
  void didUpdateWidget(covariant RunningScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.confirmStop && !oldWidget.confirmStop) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_controller.requestStopWhenConnected());
        }
      });
    }
  }

  @override
  void dispose() {
    if (_keepScreenOn) {
      _keepScreenOn = false;
      unawaited(_platform.setKeepScreenOn(false));
    }
    unawaited(_controller.stop());
    super.dispose();
  }

  void _applyKeepScreenOn(bool value) {
    if (_keepScreenOn == value) {
      return;
    }
    _keepScreenOn = value;
    unawaited(_platform.setKeepScreenOn(value));
  }

  void _handleFeedback(RunningFeedback? feedback) {
    if (!mounted || feedback == null) {
      return;
    }
    switch (feedback) {
      case RunningFeedback.saved:
        unawaited(announce(context, AppStrings.runningAnnounceSaved));
      case RunningFeedback.couldNotStart:
        showToast(context, AppStrings.runningCouldNotStart);
      case RunningFeedback.actionFailed:
        showToast(context, AppStrings.runningActionFailed);
      case RunningFeedback.couldNotSave:
        showToast(context, AppStrings.runningCouldNotSave);
      case RunningFeedback.couldNotDiscard:
        showToast(context, AppStrings.runningCouldNotDiscard);
      case RunningFeedback.discarded:
        showToast(context, AppStrings.runningAnnounceDiscarded);
    }
  }

  Future<void> _startRun() async {
    final feedback = await ref
        .read(runningControllerProvider.notifier)
        .startRun();
    _handleFeedback(feedback);
  }

  Future<void> _togglePauseResume() async {
    final feedback = await ref
        .read(runningControllerProvider.notifier)
        .togglePauseResume();
    _handleFeedback(feedback);
  }

  Future<void> _resumeInterrupted() async {
    final feedback = await ref
        .read(runningControllerProvider.notifier)
        .resumeInterruptedRun();
    _handleFeedback(feedback);
  }

  Future<void> _requestStop() async {
    await ref
        .read(runningControllerProvider.notifier)
        .requestStopConfirmation();
  }

  Future<void> _requestDiscard() async {
    ref.read(runningControllerProvider.notifier).requestDiscardConfirmation();
  }

  Future<void> _retry() async {
    await ref.read(runningControllerProvider.notifier).retry();
  }

  Future<void> _refresh() async {
    await ref.read(runningControllerProvider.notifier).refresh();
  }

  Future<void> _grantActivity() async {
    final platform = ref.read(platformServicesProvider);
    await platform.requestOrOpenActivityPermission();
    if (!mounted) {
      return;
    }
    await ref.read(runningControllerProvider.notifier).onPermissionsChanged();
  }

  Future<void> _openNotificationSettings() async {
    final platform = ref.read(platformServicesProvider);
    final notificationsAllowed = ref
        .read(runningControllerProvider)
        .environment
        .notificationsAllowed;
    if (!notificationsAllowed) {
      await platform.requestNotificationPermission();
    } else {
      final opened = await platform.openNotificationSettings();
      if (!opened && mounted) {
        showToast(
          context,
          AppStrings.runningStatusNotificationsBody,
          long: true,
        );
      }
    }
    if (!mounted) {
      return;
    }
    await ref.read(runningControllerProvider.notifier).onPermissionsChanged();
  }

  Future<void> _presentStopDialog(RunningStopConfirmation confirmation) async {
    if (_dialogOpen || !mounted) {
      return;
    }
    _dialogOpen = true;
    final stepsText = confirmation.stepCount == null
        ? AppStrings.runningStopStepsUnknown
        : AppStrings.runningStopSteps(
            FormatUtils.intText(confirmation.stepCount!),
          );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.runningStopConfirmTitle),
        content: Text(
          AppStrings.runningStopConfirmMessage(
            FormatUtils.clockText(confirmation.durationMs),
            stepsText,
          ),
        ),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('running_stop_dismiss'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.textSecondary,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: Text(
              confirmation.interrupted
                  ? AppStrings.actionCancel
                  : AppStrings.runningKeepRunning,
            ),
          ),
          TextButton(
            key: const ValueKey<String>('running_stop_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.accent,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.runningConfirmButton),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (!mounted) {
      return;
    }
    if (confirmed == true) {
      final feedback = await ref
          .read(runningControllerProvider.notifier)
          .confirmFinish();
      _handleFeedback(feedback);
    } else {
      ref.read(runningControllerProvider.notifier).dismissStopConfirmation();
    }
  }

  Future<void> _presentDiscardDialog() async {
    if (_dialogOpen || !mounted) {
      return;
    }
    _dialogOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.runningDiscardTitle),
        content: const Text(AppStrings.runningDiscardMessage),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('running_discard_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.textSecondary,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const ValueKey<String>('running_discard_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.negative,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.runningDiscardConfirm),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (!mounted) {
      return;
    }
    if (confirmed == true) {
      final feedback = await ref
          .read(runningControllerProvider.notifier)
          .confirmDiscard();
      _handleFeedback(feedback);
    } else {
      ref.read(runningControllerProvider.notifier).dismissDiscardConfirmation();
    }
  }

  void _onStateChanged(RunningUiState? previous, RunningUiState next) {
    final current = next.snapshot.status;
    final before = _previousStatus;
    _previousStatus = current;
    final terminal =
        next.finishing || next.summary != null || next.error != null;
    if (before != null && before != current && !terminal) {
      final String? message;
      switch (current) {
        case RunningSnapshotStatus.running:
          message = before == RunningSnapshotStatus.paused
              ? AppStrings.runningAnnounceResumed
              : AppStrings.runningAnnounceStarted;
        case RunningSnapshotStatus.paused:
          message = AppStrings.runningAnnouncePaused;
        case RunningSnapshotStatus.interrupted:
          message = AppStrings.runningAnnounceInterrupted;
        case RunningSnapshotStatus.ready:
          message = null;
      }
      if (message != null && mounted) {
        unawaited(announce(context, message));
      }
    }
    _applyKeepScreenOn(
      current == RunningSnapshotStatus.running &&
          !next.finishing &&
          next.summary == null &&
          next.error == null,
    );
    if (next.stopConfirmation != null &&
        previous?.stopConfirmation != next.stopConfirmation) {
      final confirmation = next.stopConfirmation!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_presentStopDialog(confirmation));
        }
      });
    }
    if (next.discardConfirmation && previous?.discardConfirmation != true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_presentDiscardDialog());
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RunningUiState>(runningControllerProvider, _onStateChanged);
    final state = ref.watch(runningControllerProvider);

    final navBottomInset = MediaQuery.paddingOf(context).bottom;
    return ResumeListener(
      onResume: _refresh,
      child: Scaffold(
        backgroundColor: WiseColors.bg,
        body: Stack(
          children: <Widget>[
            const Positioned.fill(child: WiseGlassBackdrop()),
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: wiseScreenPadding(
                  context,
                  top: WiseDimens.spaceLg,
                  bottom: WiseDimens.spaceXxl + navBottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _RunHeader(onClose: widget.onClose),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                      child: Text(
                        AppStrings.runningSubtitle,
                        style: WiseType.secondary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
                      child: _StateLabel(state: state),
                    ),
                    const SizedBox(height: WiseDimens.spaceMd),
                    _TimerCard(
                      timerMs:
                          state.summary?.durationMs ?? state.snapshot.durationMs,
                    ),
                    const SizedBox(height: WiseDimens.spaceLg),
                    ..._buildActions(state),
                    ..._buildBody(state),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions(RunningUiState state) {
    final status = state.snapshot.status;
    final ready = status == RunningSnapshotStatus.ready;
    final running = status == RunningSnapshotStatus.running;
    final paused = status == RunningSnapshotStatus.paused;
    final interrupted = status == RunningSnapshotStatus.interrupted;
    final terminal =
        state.finishing || state.summary != null || state.error != null;
    final widgets = <Widget>[];
    if (ready && !terminal) {
      widgets.add(
        WisePrimaryButton(
          key: const ValueKey<String>('running_start'),
          text: AppStrings.runningStart,
          enabled: state.connected,
          onPressed: _startRun,
          expand: true,
        ),
      );
    }
    if ((running || paused) && !terminal) {
      widgets.add(
        Row(
          children: <Widget>[
            Expanded(
              child: WisePrimaryButton(
                key: const ValueKey<String>('running_pause_resume'),
                text: paused
                    ? AppStrings.runningResume
                    : AppStrings.runningPause,
                enabled: state.connected,
                onPressed: _togglePauseResume,
                expand: true,
              ),
            ),
            const SizedBox(width: WiseDimens.spaceMd),
            Expanded(
              child: WiseDestructiveButton(
                key: const ValueKey<String>('running_stop'),
                text: AppStrings.runningStop,
                enabled: state.connected,
                onPressed: _requestStop,
                expand: true,
              ),
            ),
          ],
        ),
      );
    }
    if (interrupted && !terminal) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
          child: _buildRecoveryCard(state),
        ),
      );
    }
    widgets.add(
      Padding(
        padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
        child: _buildMetrics(state),
      ),
    );
    return widgets;
  }

  List<Widget> _buildBody(RunningUiState state) {
    final status = state.snapshot.status;
    final ready = status == RunningSnapshotStatus.ready;
    final session =
        status == RunningSnapshotStatus.running ||
        status == RunningSnapshotStatus.paused ||
        status == RunningSnapshotStatus.interrupted;
    final summary = state.summary;
    final error = state.error;
    final terminal = state.finishing || summary != null || error != null;
    final widgets = <Widget>[];
    if (!terminal && (ready || session)) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
          child: _buildStatusCard(state),
        ),
      );
    }
    if (state.finishing) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.only(top: WiseDimens.spaceMd),
          child: _FinishingCard(),
        ),
      );
    }
    if (summary != null && !state.finishing) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
          child: _buildSummaryCard(summary),
        ),
      );
    }
    if (error != null && !state.finishing) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
          child: _buildErrorCard(error),
        ),
      );
    }
    if (session && !terminal) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
          child: Text(
            AppStrings.runningBackNote,
            key: const ValueKey<String>('running_back_note'),
            style: WiseType.caption,
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _buildRecoveryCard(RunningUiState state) {
    return WiseCard(
      key: const ValueKey<String>('running_recovery_card'),
      containerColor: WiseColors.surfaceRaised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: WiseColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restore_rounded,
                  size: 18,
                  color: WiseColors.accent,
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              Expanded(
                child: Text(
                  AppStrings.runningRecoveryTitle,
                  style: WiseType.sectionTitleCompact,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(
              AppStrings.runningRecoveryBody,
              style: WiseType.secondary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('running_recovery_resume'),
              text: AppStrings.runningResume,
              enabled: state.connected,
              onPressed: _resumeInterrupted,
              expand: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: WiseSecondaryButton(
              key: const ValueKey<String>('running_recovery_finish'),
              text: AppStrings.runningRecoveryFinish,
              enabled: state.connected,
              onPressed: _requestStop,
              expand: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: WiseDestructiveButton(
              key: const ValueKey<String>('running_recovery_discard'),
              text: AppStrings.runningRecoveryDiscard,
              enabled: state.connected,
              onPressed: _requestDiscard,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics(RunningUiState state) {
    final summary = state.summary;
    final steps = summary != null
        ? summary.stepCount
        : state.snapshot.stepCount;
    final cadence = summary != null ? null : state.snapshot.cadence;
    final stepsValue = steps == null
        ? AppStrings.runningDash
        : FormatUtils.intText(steps);
    final stepsDescription = steps == null
        ? AppStrings.runningStepsUnavailableAccessibility
        : AppStrings.runningStepsAccessibility(FormatUtils.intText(steps));
    final cadenceValue = cadence == null
        ? AppStrings.runningDash
        : FormatUtils.intText(cadence);
    final cadenceDescription = cadence == null
        ? AppStrings.runningCadenceUnavailableAccessibility
        : AppStrings.runningCadenceAccessibility(cadence);
    return Row(
      children: <Widget>[
        Expanded(
          child: _MetricCard(
            label: AppStrings.runningStepsLabel,
            value: stepsValue,
            description: stepsDescription,
            helper: AppStrings.runningStepsHelper,
            tag: 'running_steps',
            valueColor: WiseColors.accent,
          ),
        ),
        const SizedBox(width: WiseDimens.spaceMd),
        Expanded(
          child: _MetricCard(
            label: AppStrings.runningCadenceLabel,
            value: cadenceValue,
            description: cadenceDescription,
            helper: AppStrings.runningCadenceHelper,
            tag: 'running_cadence',
            valueColor: WiseColors.count,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(RunningUiState state) {
    final env = state.environment;
    final runState = state.snapshot.status != RunningSnapshotStatus.ready;
    final String title;
    final String body;
    var showActivity = false;
    var showNotificationSettings = false;
    if (!env.sensorAvailable) {
      title = AppStrings.runningStatusTimerOnlyTitle;
      body = AppStrings.runningStatusNoSensorBody;
    } else if (!env.activityPermissionGranted) {
      title = AppStrings.runningStatusTimerOnlyTitle;
      body = AppStrings.runningStatusActivityBody;
      showActivity = true;
    } else if (!env.notificationsAllowed) {
      title = AppStrings.runningStatusNotificationsTitle;
      body = AppStrings.runningStatusNotificationsBody;
      showNotificationSettings = true;
    } else if (runState && state.snapshot.foregroundTracking) {
      title = AppStrings.runningStatusBackgroundOnTitle;
      body = AppStrings.runningStatusBackgroundOnBody;
    } else if (runState) {
      title = AppStrings.runningStatusBackgroundOffTitle;
      body = AppStrings.runningStatusBackgroundOffBody;
    } else {
      title = AppStrings.runningStatusReadyTitle;
      body = AppStrings.runningStatusReadyBody;
    }
    return WiseCard(
      key: const ValueKey<String>('running_status_card'),
      padding: const EdgeInsets.all(WiseDimens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            key: const ValueKey<String>('running_status_title'),
            style: WiseType.sectionTitle,
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: Text(body, style: WiseType.secondary),
          ),
          if (showActivity)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
              child: WiseSecondaryButton(
                key: const ValueKey<String>('running_grant_activity'),
                text: AppStrings.runningGrantActivity,
                onPressed: _grantActivity,
                expand: true,
              ),
            ),
          if (showNotificationSettings)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
              child: WiseSecondaryButton(
                key: const ValueKey<String>('running_notification_settings'),
                text: AppStrings.runningOpenNotificationSettings,
                onPressed: _openNotificationSettings,
                expand: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(RunningSummary summary) {
    final stepsText = summary.stepCount == null
        ? AppStrings.runningStopStepsUnknown
        : AppStrings.runningStopSteps(FormatUtils.intText(summary.stepCount!));
    return WiseCard(
      key: const ValueKey<String>('running_summary_card'),
      containerColor: WiseColors.positiveSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.check_circle_rounded,
                size: 22,
                color: WiseColors.positive,
              ),
              const SizedBox(width: WiseDimens.spaceSm),
              Expanded(
                child: Text(
                  AppStrings.runningSavedTitle,
                  style: WiseType.sectionTitleCompact.copyWith(
                    color: WiseColors.positive,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(
              AppStrings.runningSavedDetails(
                FormatUtils.clockText(summary.durationMs),
                stepsText,
              ),
              key: const ValueKey<String>('running_summary_details'),
              style: WiseType.bodyStrong,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(AppStrings.runningSavedBody, style: WiseType.secondary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('running_summary_done'),
              text: AppStrings.runningDone,
              onPressed: widget.onClose,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(RunningScreenError error) {
    return WiseCard(
      key: const ValueKey<String>('running_error_card'),
      containerColor: WiseColors.negativeSoft,
      padding: const EdgeInsets.all(WiseDimens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            error.title,
            key: const ValueKey<String>('running_error_title'),
            style: WiseType.sectionTitleCompact.copyWith(
              color: WiseColors.negative,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: Text(
              error.body,
              key: const ValueKey<String>('running_error_body'),
              style: WiseType.secondary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: WisePrimaryButton(
              key: const ValueKey<String>('running_retry'),
              text: AppStrings.runningRetry,
              onPressed: _retry,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _RunHeader extends StatelessWidget {
  const _RunHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        WiseIconButton(
          key: const ValueKey<String>('running_close'),
          onPressed: onClose,
          icon: Icons.chevron_left_rounded,
          semanticLabel: AppStrings.runningClose,
        ),
        const SizedBox(width: WiseDimens.spaceMd),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              AppStrings.titleRun,
              style: WiseType.screenTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class _StateLabel extends StatelessWidget {
  const _StateLabel({required this.state});

  final RunningUiState state;

  @override
  Widget build(BuildContext context) {
    final String text;
    final Color tone;
    if (state.error != null) {
      text = AppStrings.runningStateError;
      tone = WiseColors.negative;
    } else if (state.finishing) {
      text = AppStrings.runningStateSaving;
      tone = WiseColors.warning;
    } else if (state.summary != null) {
      text = AppStrings.runningStateSaved;
      tone = WiseColors.positive;
    } else if (state.snapshot.status == RunningSnapshotStatus.running) {
      text = AppStrings.runningStateRunning;
      tone = WiseColors.positive;
    } else if (state.snapshot.status == RunningSnapshotStatus.paused) {
      text = AppStrings.runningStatePaused;
      tone = WiseColors.warning;
    } else if (state.snapshot.status == RunningSnapshotStatus.interrupted) {
      text = AppStrings.runningStateInterrupted;
      tone = WiseColors.warning;
    } else {
      text = AppStrings.runningStateReady;
      tone = WiseColors.accent;
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: StatusPill(
        label: text,
        color: tone,
        labelKey: const ValueKey<String>('running_state_label'),
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.timerMs});

  final int timerMs;

  @override
  Widget build(BuildContext context) {
    final clock = FormatUtils.clockText(timerMs);
    final description = AppStrings.runningTimerAccessibility(clock);
    return GlassCard(
      tone: GlassTone.hero,
      padding: const EdgeInsets.all(WiseDimens.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(AppStrings.runningTimerLabel, style: WiseType.overline),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Semantics(
                label: description,
                excludeSemantics: true,
                child: Text(
                  clock,
                  key: const ValueKey<String>('running_timer'),
                  style: WiseType.hero.copyWith(color: WiseColors.accent),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.description,
    required this.helper,
    required this.tag,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String description;
  final String helper;
  final String tag;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      padding: const EdgeInsets.all(WiseDimens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: WiseType.caption),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Semantics(
                label: description,
                excludeSemantics: true,
                child: Text(
                  value,
                  key: ValueKey<String>(tag),
                  style: WiseType.timer.copyWith(color: valueColor),
                  maxLines: 1,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: Text(helper, style: WiseType.caption),
          ),
        ],
      ),
    );
  }
}

class _FinishingCard extends StatelessWidget {
  const _FinishingCard();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = WiseMotion.reduced(context);
    return WiseCard(
      key: const ValueKey<String>('running_finishing_card'),
      padding: const EdgeInsets.all(WiseDimens.spaceLg),
      child: Row(
        children: <Widget>[
          if (!reduceMotion)
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                key: ValueKey<String>('running_finishing_progress'),
                color: WiseColors.accent,
                strokeWidth: 3,
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(left: WiseDimens.spaceMd),
            child: Text(AppStrings.runningSaving, style: WiseType.bodyStrong),
          ),
        ],
      ),
    );
  }
}
