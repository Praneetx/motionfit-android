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
import '../../../shared/widgets/step_history_row.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_form_fields.dart';
import '../../settings/domain/tracking_mode_resolver.dart';
import '../domain/daily_steps.dart';
import 'steps_controller.dart';

typedef _StepsTrackingStatus = ({String label, String detail});

_StepsTrackingStatus _resolveTrackingStatus(TrackingStatusInfo info) {
  switch (info.mode) {
    case TrackingMode.active:
      return (
        label: AppStrings.trackingStatusActive,
        detail: AppStrings.stepsTrackingActiveDetail,
      );
    case TrackingMode.appOpenOnly:
      return (
        label: AppStrings.trackingStatusAppOpenOnly,
        detail: info.notificationsAllowed
            ? AppStrings.stepsTrackingAppOpenFallback
            : AppStrings.stepsTrackingAppOpenNotifications,
      );
    case TrackingMode.unavailable:
      return (
        label: AppStrings.trackingStatusUnavailable,
        detail: !info.sensorAvailable
            ? AppStrings.stepsTrackingUnavailableSensor
            : AppStrings.stepsTrackingUnavailablePermission,
      );
    case TrackingMode.off:
      return (
        label: AppStrings.trackingStatusOff,
        detail: AppStrings.stepsTrackingOffDetail,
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
        backgroundColor: WiseColors.canvasSoft,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              WiseDimens.screenMargin,
              WiseDimens.spaceXl,
              WiseDimens.screenMargin,
              WiseDimens.spaceXxl + bottomInset,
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
                            top: WiseDimens.spaceXs,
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
                                  style: WiseType.hero,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceSm,
                          ),
                          child: Text(
                            AppStrings.stepsGoHint,
                            style: WiseType.caption,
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
                        Text(
                          AppStrings.stepsTrackingTitle,
                          style: WiseType.sectionTitle,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceSm,
                          ),
                          child: Semantics(
                            label: AppStrings.trackingStatusDescription(
                              tracking.label,
                            ),
                            excludeSemantics: true,
                            child: Text(
                              tracking.label,
                              key: const ValueKey<String>(
                                'steps_tracking_status',
                              ),
                              style: WiseType.metric,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: WiseDimens.spaceXs,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          AppStrings.stepsHistoryTitle,
                          style: WiseType.sectionTitle,
                        ),
                        if (state.history.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceSm,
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
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceSm,
                            ),
                            child: Column(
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
                                    onTap: () =>
                                        _selectRecord(state.history[index]),
                                  ),
                                  if (index != state.history.length - 1)
                                    Container(
                                      width: double.infinity,
                                      height: WiseDimens.hairline,
                                      color: WiseColors.canvasSoft,
                                    ),
                                ],
                              ],
                            ),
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
        IconButton(
          key: const ValueKey<String>('steps_back'),
          onPressed: onBack,
          icon: const Icon(
            Icons.arrow_back,
            color: WiseColors.ink,
            semanticLabel: AppStrings.actionBack,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: WiseDimens.spaceXs),
            child: Semantics(
              header: true,
              child: Text(
                AppStrings.titleSteps,
                style: WiseType.screenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey<String>('steps_add'),
          onPressed: onAddSteps,
          icon: Icon(
            Icons.add,
            color: WiseColors.ink,
            semanticLabel: addDescription,
          ),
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
          Text(widget.dateLabel, style: WiseType.sectionTitle),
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
          child: const Text(AppStrings.actionCancel),
        ),
        TextButton(
          key: const ValueKey<String>('steps_dialog_save'),
          onPressed: _saving ? null : _save,
          child: const Text(AppStrings.actionSave),
        ),
      ],
    );
  }
}
