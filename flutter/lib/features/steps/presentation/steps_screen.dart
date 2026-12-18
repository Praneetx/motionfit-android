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
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../platform/platform_services.dart';
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/step_history_row.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_form_fields.dart';
import '../../settings/domain/tracking_mode_resolver.dart';
import '../domain/daily_steps.dart';
import 'steps_controller.dart';

typedef _StepsTrackingStatus = ({String label, String detail, Color tone});

_StepsTrackingStatus _resolveTrackingStatus(TrackingStatusInfo info) {
  switch (info.mode) {
    case TrackingMode.active:
      return (
        label: AppStrings.trackingStatusActive,
        detail: AppStrings.stepsTrackingActiveDetail,
        tone: WiseColors.positive,
      );
    case TrackingMode.appOpenOnly:
      return (
        label: AppStrings.trackingStatusAppOpenOnly,
        detail: info.notificationsAllowed
            ? AppStrings.stepsTrackingAppOpenFallback
            : AppStrings.stepsTrackingAppOpenNotifications,
        tone: WiseColors.warning,
      );
    case TrackingMode.unavailable:
      return (
        label: AppStrings.trackingStatusUnavailable,
        detail: !info.sensorAvailable
            ? AppStrings.stepsTrackingUnavailableSensor
            : AppStrings.stepsTrackingUnavailablePermission,
        tone: WiseColors.negative,
      );
    case TrackingMode.off:
      return (
        label: AppStrings.trackingStatusOff,
        detail: AppStrings.stepsTrackingOffDetail,
        tone: WiseColors.textSecondary,
      );
  }
}

String _stepErrorMessage(ValidationError error) {
  return switch (error) {
    ValidationError.empty => AppStrings.stepsErrorEmpty,
    ValidationError.negative => AppStrings.stepsErrorNegative,
    ValidationError.tooLarge => AppStrings.stepsErrorTooLarge,
    _ => AppStrings.stepsErrorNotNumber,
  };
}

class StepsScreen extends ConsumerStatefulWidget {
  const StepsScreen({
    super.key,
    required this.dateIso,
    required this.onBack,
    required this.onManageTracking,
  });

  final String dateIso;
  final VoidCallback onBack;
  final VoidCallback onManageTracking;

  @override
  ConsumerState<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends ConsumerState<StepsScreen> {
  late String _selectedDate = DateUtils.isValidIsoDate(widget.dateIso)
      ? widget.dateIso
      : DateUtils.todayIso();
  TrackingStatusInfo? _status;
  StreamSubscription<void>? _statusSubscription;
  StreamSubscription<void>? _stepsSubscription;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(stepsControllerProvider.notifier).load(_selectedDate);
      unawaited(_refreshStatus());
    });
    final platform = ref.read(platformServicesProvider);
    _statusSubscription = platform.trackingStatusChanges().listen(
      (_) => _reloadFromPlatform(),
    );
    _stepsSubscription = platform.stepsChanges.listen(
      (_) => _reloadFromPlatform(),
    );
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _stepsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    final info = await ref.read(platformServicesProvider).trackingStatus();
    if (!mounted) {
      return;
    }
    setState(() => _status = info);
  }

  void _reloadFromPlatform() {
    if (!mounted) {
      return;
    }
    ref.read(stepsControllerProvider.notifier).load(_selectedDate);
    unawaited(_refreshStatus());
  }

  void _onResume() {
    final platform = ref.read(platformServicesProvider);
    unawaited(platform.refreshTracking());
    ref.read(stepsControllerProvider.notifier).load(_selectedDate);
    unawaited(_refreshStatus());
  }

  void _selectRecord(DailySteps record) {
    final date = record.activityDate;
    if (date == null || date == _selectedDate) {
      return;
    }
    setState(() => _selectedDate = date);
    ref.read(stepsControllerProvider.notifier).load(date);
  }

  Future<void> _openStepDialog() async {
    if (_dialogOpen) {
      return;
    }
    _dialogOpen = true;
    final current = ref.read(stepsControllerProvider);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => _StepEntryDialog(
        initialSteps: current.selectedSteps,
        dateLabel: DateUtils.formatForDisplay(_selectedDate),
        helperText: current.autoStepsEnabled
            ? AppStrings.stepsDialogHelperAuto()
            : AppStrings.stepsDialogHelperManual(),
        onSave: _saveSteps,
      ),
    );
    _dialogOpen = false;
  }

  Future<String?> _saveSteps(String raw) async {
    final parsed = ValidationUtils.parseNonNegative(
      raw,
      ValidationUtils.maxSteps,
    );
    if (!parsed.isValid) {
      return _stepErrorMessage(parsed.error);
    }
    final dateIso = _selectedDate;
    final result = await ref
        .read(platformServicesProvider)
        .calibrateSteps(dateIso, parsed.value);
    if (!mounted) {
      return '';
    }
    if (result.isSuccess) {
      showToast(context, AppStrings.stepsSaved);
      unawaited(ref.read(stepsControllerProvider.notifier).load(dateIso));
      unawaited(_refreshStatus());
      return null;
    }
    showToast(context, AppStrings.stepsSaveFailed, long: true);
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(stepsControllerProvider);
    final displayDate = DateUtils.formatForDisplay(_selectedDate);
    final steps = state.loading ? 0 : state.selectedSteps;
    final stepsText = FormatUtils.intText(steps);
    final tracking = _resolveTrackingStatus(
      _status ??
          const TrackingStatusInfo(
            mode: TrackingMode.off,
            sensorAvailable: false,
            activityPermissionGranted: false,
            notificationsAllowed: false,
            lastStartResult: TrackingStartResult.notAttempted,
          ),
    );
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ResumeListener(
      onResume: _onResume,
      child: Scaffold(
        backgroundColor: WiseColors.bg,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: wiseScreenPadding(
              context,
              top: WiseDimens.spaceLg,
              bottom: WiseDimens.spaceXxl + bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _StepHeader(
                  addDescription: AppStrings.dashboardEditStepsOnDate(
                    displayDate,
                  ),
                  onBack: widget.onBack,
                  onAddSteps: _openStepDialog,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceXl),
                  child: WiseCard(
                    containerColor: WiseColors.heroSurface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          label: AppStrings.dashboardDateDescription(
                            displayDate,
                          ),
                          excludeSemantics: true,
                          child: Text(
                            displayDate,
                            key: const ValueKey<String>('steps_date'),
                            style: WiseType.secondary,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceSm,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: Semantics(
                              label: AppStrings.stepsSelectedValueDescription(
                                stepsText,
                                displayDate,
                              ),
                              excludeSemantics: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  stepsText,
                                  key: const ValueKey<String>('steps_value'),
                                  style: WiseType.metricHero.copyWith(
                                    color: WiseColors.accent,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceXs,
                          ),
                          child: Text(
                            AppStrings.stepsGoHint,
                            style: WiseType.caption,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceLg,
                          ),
                          child: WisePrimaryButton(
                            key: const ValueKey<String>('steps_log_steps'),
                            text: AppStrings.actionLogSteps,
                            expand: true,
                            onPressed: _openStepDialog,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                  child: WiseCard(
                    key: const ValueKey<String>('steps_tracking_card'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                AppStrings.stepsTrackingTitle,
                                style: WiseType.sectionTitle,
                              ),
                            ),
                            const SizedBox(width: WiseDimens.spaceSm),
                            Semantics(
                              label: AppStrings.trackingStatusDescription(
                                tracking.label,
                              ),
                              excludeSemantics: true,
                              child: StatusPill(
                                label: tracking.label,
                                color: tracking.tone,
                                labelKey: const ValueKey<String>(
                                  'steps_tracking_status',
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceMd,
                          ),
                          child: Text(
                            tracking.detail,
                            key: const ValueKey<String>(
                              'steps_tracking_detail',
                            ),
                            style: WiseType.secondary,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceLg,
                          ),
                          child: WiseSecondaryButton(
                            key: const ValueKey<String>(
                              'steps_manage_tracking',
                            ),
                            text: AppStrings.stepsTrackingManage,
                            expand: true,
                            onPressed: widget.onManageTracking,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                  child: WiseCard(
                    key: const ValueKey<String>('steps_history_card'),
                    padding: const EdgeInsets.all(WiseDimens.spaceSm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            WiseDimens.spaceMd,
                            WiseDimens.spaceMd,
                            WiseDimens.spaceMd,
                            WiseDimens.spaceSm,
                          ),
                          child: Text(
                            AppStrings.stepsHistoryTitle,
                            style: WiseType.sectionTitle,
                          ),
                        ),
                        if (state.history.isEmpty)
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              WiseDimens.spaceMd,
                              WiseDimens.spaceXs,
                              WiseDimens.spaceMd,
                              WiseDimens.spaceMd,
                            ),
                            child: Text(
                              AppStrings.stepsHistoryEmpty,
                              key: const ValueKey<String>(
                                'steps_history_empty',
                              ),
                              style: WiseType.secondary,
                            ),
                          )
                        else
                          Column(
                            key: const ValueKey<String>('steps_history_list'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (
                                var index = 0;
                                index < state.history.length;
                                index++
                              ) ...<Widget>[
                                StepHistoryRow(
                                  record: state.history[index],
                                  selected:
                                      state.history[index].activityDate ==
                                      _selectedDate,
                                  onTap: () =>
                                      _selectRecord(state.history[index]),
                                ),
                                if (index != state.history.length - 1)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: WiseDimens.spaceMd,
                                    ),
                                    child: Container(
                                      width: double.infinity,
                                      height: WiseDimens.hairline,
                                      color: WiseColors.hairline,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.addDescription,
    required this.onBack,
    required this.onAddSteps,
  });

  final String addDescription;
  final VoidCallback onBack;
  final VoidCallback onAddSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        WiseIconButton(
          key: const ValueKey<String>('steps_back'),
          icon: Icons.arrow_back_rounded,
          semanticLabel: AppStrings.actionBack,
          onPressed: onBack,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: WiseDimens.spaceMd),
            child: Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.titleSteps,
                  style: WiseType.screenTitle,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ),
        ),
        WiseIconButton(
          key: const ValueKey<String>('steps_add'),
          icon: Icons.add_rounded,
          tone: WiseIconButtonTone.accent,
          semanticLabel: addDescription,
          onPressed: onAddSteps,
        ),
      ],
    );
  }
}

class _StepEntryDialog extends StatefulWidget {
  const _StepEntryDialog({
    required this.initialSteps,
    required this.dateLabel,
    required this.helperText,
    required this.onSave,
  });

  final int initialSteps;
  final String dateLabel;
  final String helperText;
  final Future<String?> Function(String raw) onSave;

  @override
  State<_StepEntryDialog> createState() => _StepEntryDialogState();
}

class _StepEntryDialogState extends State<_StepEntryDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialSteps.toString(),
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    final message = await widget.onSave(_controller.text);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    if (message == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = message.isEmpty ? null : message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.stepsDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.dateLabel, style: WiseType.cardTitle),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: Text(widget.helperText, style: WiseType.secondary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WiseTextField(
              key: const ValueKey<String>('steps_dialog_input'),
              controller: _controller,
              label: AppStrings.stepsFieldLabel,
              keyboardType: TextInputType.number,
              errorText: _error,
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('steps_dialog_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: WiseColors.textSecondary,
            minimumSize: const Size(
              WiseDimens.touchMin,
              WiseDimens.touchMin,
            ),
          ),
          child: const Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const ValueKey<String>('steps_dialog_save'),
          onPressed: _saving ? null : _save,
          style: TextButton.styleFrom(
            foregroundColor: WiseColors.accent,
            disabledForegroundColor: WiseColors.textMuted,
            minimumSize: const Size(
              WiseDimens.touchMin,
              WiseDimens.touchMin,
            ),
          ),
          child: const Text(AppStrings.actionSave),
        ),
      ],
    );
  }
}
