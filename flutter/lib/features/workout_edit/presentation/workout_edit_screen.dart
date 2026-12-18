import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/toast.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_form_fields.dart';
import '../../workouts/domain/workout.dart';
import 'workout_edit_controller.dart';
import 'workout_edit_state.dart';

const int _maxNotesLength = 500;
const int _maxDurationDigits = 4;

final DateFormat _timestampFormat = DateFormat('dd MMM yyyy, HH:mm', 'en_US');

String? _formatTimestamp(String? iso) {
  if (iso == null || iso.trim().isEmpty) {
    return null;
  }
  if (!DateUtils.isValidTimestamp(iso)) {
    return iso;
  }
  try {
    final parsed = DateTime.parse(iso);
    return _timestampFormat.format(parsed);
  } catch (_) {
    return iso;
  }
}

String? _metaCaption(Workout? existing) {
  if (existing == null) {
    return null;
  }
  final created = _formatTimestamp(existing.createdAt);
  final updated = _formatTimestamp(existing.updatedAt);
  if (created == null) {
    return null;
  }
  if (updated != null && updated != created) {
    return '${AppStrings.workoutAdded(created)}   '
        '${AppStrings.workoutUpdatedAt(updated)}';
  }
  return AppStrings.workoutAdded(created);
}

class WorkoutEditScreen extends ConsumerStatefulWidget {
  const WorkoutEditScreen({
    super.key,
    required this.workoutId,
    required this.dateIso,
    required this.onDone,
  });

  final int workoutId;
  final String dateIso;
  final VoidCallback onDone;

  @override
  ConsumerState<WorkoutEditScreen> createState() => _WorkoutEditScreenState();
}

class _WorkoutEditScreenState extends ConsumerState<WorkoutEditScreen> {
  late String _typeName = Workout.types.first;
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  late String _selectedDate = DateUtils.isValidIsoDate(widget.dateIso)
      ? widget.dateIso
      : DateUtils.todayIso();
  bool _populated = false;
  bool _durationError = false;
  bool _notesError = false;
  bool _missingHandled = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final notifier = ref.read(workoutEditControllerProvider.notifier);
      if (widget.workoutId > 0) {
        notifier.load(widget.workoutId);
      } else {
        notifier.reset();
      }
    });
  }

  @override
  void dispose() {
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _applyExisting(Workout loaded) {
    _populated = true;
    setState(() {
      _typeName = loaded.workoutType ?? _typeName;
      _selectedDate = loaded.workoutDate ?? _selectedDate;
      _durationController.text = loaded.durationMinutes.toString();
      _notesController.text = loaded.notes ?? '';
    });
  }

  Future<void> _pickDate() async {
    final current = DateUtils.parseIsoDate(_selectedDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDate = DateUtils.formatIso(
        DateTime(picked.year, picked.month, picked.day),
      );
    });
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final controller = ref.read(workoutEditControllerProvider.notifier);
    final existing = ref.read(workoutEditControllerProvider).workout;
    if (widget.workoutId > 0 && existing == null) {
      return;
    }
    if (!DateUtils.isValidIsoDate(_selectedDate)) {
      showToast(context, AppStrings.workoutDateInvalid);
      return;
    }
    final parsed = ValidationUtils.parsePositive(
      _durationController.text,
      ValidationUtils.maxMinutes,
    );
    if (!parsed.isValid) {
      setState(() {
        _durationError = true;
      });
      return;
    }
    final trimmedNotes = _notesController.text.trim();
    final notes = trimmedNotes.isEmpty ? null : trimmedNotes;
    if (notes != null && notes.length > _maxNotesLength) {
      setState(() {
        _notesError = true;
      });
      return;
    }
    var workout = Workout(
      workoutType: _typeName,
      workoutDate: _selectedDate,
      durationMinutes: parsed.value,
      notes: notes,
    );
    if (existing != null) {
      final durationSeconds = existing.durationSeconds;
      workout = Workout(
        workoutType: workout.workoutType,
        workoutDate: workout.workoutDate,
        durationMinutes: workout.durationMinutes,
        notes: workout.notes,
        id: existing.id,
        durationSeconds: durationSeconds == null
            ? null
            : (parsed.value == existing.durationMinutes
                  ? durationSeconds
                  : parsed.value * 60),
        stepCount: existing.stepCount,
      );
    }
    final hadExisting = existing != null;
    setState(() => _saving = true);
    final OperationResult result;
    try {
      result = await controller.save(workout);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      showToast(
        context,
        hadExisting ? AppStrings.workoutUpdated : AppStrings.workoutSaved,
      );
      widget.onDone();
    } else {
      showToast(context, result.message ?? AppStrings.genericError, long: true);
    }
  }

  Future<void> _confirmDelete(Workout existing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.workoutDeleteTitle),
        content: const Text(AppStrings.workoutDeleteMessage),
        actions: <Widget>[
          TextButton(
            key: const ValueKey('workout_edit_delete_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.textSecondary,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const ValueKey('workout_edit_delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: WiseColors.negative,
              minimumSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
            ),
            child: const Text(AppStrings.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final result = await ref
        .read(workoutEditControllerProvider.notifier)
        .delete(existing.id);
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      showToast(context, AppStrings.workoutDeleted);
      widget.onDone();
    } else {
      showToast(context, result.message ?? AppStrings.genericError, long: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutEditControllerProvider);
    ref.listen<WorkoutEditState>(workoutEditControllerProvider, (
      WorkoutEditState? previous,
      WorkoutEditState next,
    ) {
      final loaded = next.workout;
      if (loaded != null && !_populated) {
        _applyExisting(loaded);
      }
      if (next.missing && !_missingHandled) {
        _missingHandled = true;
        showToast(context, AppStrings.workoutMissing, long: true);
        widget.onDone();
      }
    });
    final existing = state.workout;
    final metaCaption = _metaCaption(existing);
    final recordedDurationSeconds = existing?.durationSeconds;
    final recordedDuration = recordedDurationSeconds == null
        ? null
        : FormatUtils.clockText(recordedDurationSeconds * 1000);
    final recordedSteps = existing == null
        ? null
        : (existing.stepCount == null
              ? AppStrings.workoutRecordedStepsUnavailable
              : FormatUtils.intText(existing.stepCount!));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: WiseColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: wiseScreenPadding(
                  context,
                  top: WiseDimens.spaceLg,
                  bottom: WiseDimens.spaceXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        WiseIconButton(
                          key: const ValueKey('workout_edit_back'),
                          icon: Icons.arrow_back_rounded,
                          semanticLabel: AppStrings.actionBack,
                          onPressed: widget.onDone,
                        ),
                        const SizedBox(width: WiseDimens.spaceMd),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              existing != null
                                  ? AppStrings.titleEditWorkout
                                  : AppStrings.titleAddWorkout,
                              style: WiseType.screenTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (metaCaption != null)
                      Padding(
                        padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                        child: Text(
                          metaCaption,
                          key: const ValueKey('workout_edit_meta'),
                          style: WiseType.caption,
                        ),
                      ),
                    if (recordedDuration != null)
                      Padding(
                        padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                        child: WiseCard(
                          key: const ValueKey('workout_edit_recorded_card'),
                          containerColor: WiseColors.heroSurface,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.directions_run_rounded,
                                    size: 18,
                                    color: WiseColors.positive,
                                  ),
                                  SizedBox(width: WiseDimens.spaceSm),
                                  Expanded(
                                    child: Text(
                                      AppStrings.workoutRunningMetricsTitle,
                                      style: WiseType.cardTitle,
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: WiseDimens.spaceXs,
                                ),
                                child: Text(
                                  AppStrings.workoutRunningMetricsCaption,
                                  style: WiseType.secondary,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: WiseDimens.spaceMd,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    const Expanded(
                                      child: Text(
                                        AppStrings.workoutRecordedDurationLabel,
                                        style: WiseType.secondary,
                                      ),
                                    ),
                                    Text(
                                      recordedDuration,
                                      key: const ValueKey(
                                        'workout_edit_recorded_duration',
                                      ),
                                      style: WiseType.metricSmall,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: WiseDimens.spaceSm,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    const Expanded(
                                      child: Text(
                                        AppStrings.workoutRecordedStepsLabel,
                                        style: WiseType.secondary,
                                      ),
                                    ),
                                    Text(
                                      recordedSteps ?? '',
                                      key: const ValueKey(
                                        'workout_edit_recorded_steps',
                                      ),
                                      style: WiseType.metricSmall.copyWith(
                                        color: WiseColors.positive,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceXl),
                      child: WiseDropdownField(
                        label: AppStrings.workoutTypeLabel,
                        value: _typeName,
                        options: Workout.types,
                        fieldKey: const ValueKey('workout_edit_type'),
                        onSelect: (String value) {
                          setState(() {
                            _typeName = value;
                          });
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: WiseDimens.spaceLg),
                      child: Text(
                        AppStrings.labelDate,
                        style: WiseType.overline,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                      child: WiseTertiaryButton(
                        key: const ValueKey('workout_edit_date'),
                        text: DateUtils.formatForDisplay(_selectedDate),
                        expand: true,
                        onPressed: _pickDate,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                      child: WiseTextField(
                        key: const ValueKey('workout_edit_duration'),
                        controller: _durationController,
                        label: AppStrings.workoutDurationLabel,
                        keyboardType: TextInputType.number,
                        errorText: _durationError
                            ? AppStrings.workoutDurationRequired
                            : null,
                        onChanged: (String value) {
                          if (_durationError) {
                            setState(() {
                              _durationError = false;
                            });
                          }
                          final filtered = value.replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );
                          final limited = filtered.length > _maxDurationDigits
                              ? filtered.substring(0, _maxDurationDigits)
                              : filtered;
                          if (limited != value) {
                            _durationController.value = TextEditingValue(
                              text: limited,
                              selection: TextSelection.collapsed(
                                offset: limited.length,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                      child: WiseTextField(
                        key: const ValueKey('workout_edit_notes'),
                        controller: _notesController,
                        label: AppStrings.workoutNotesField,
                        minLines: 3,
                        maxLines: 6,
                        errorText: _notesError
                            ? AppStrings.workoutNotesTooLong
                            : null,
                        onChanged: (String value) {
                          if (_notesError) {
                            setState(() {
                              _notesError = false;
                            });
                          }
                          if (value.length > _maxNotesLength) {
                            final limited = value.substring(0, _maxNotesLength);
                            _notesController.value = TextEditingValue(
                              text: limited,
                              selection: TextSelection.collapsed(
                                offset: limited.length,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    if (existing != null)
                      Padding(
                        padding: const EdgeInsets.only(top: WiseDimens.spaceXl),
                        child: WiseDestructiveButton(
                          key: const ValueKey('workout_edit_delete'),
                          text: AppStrings.workoutDeleteWorkout,
                          expand: true,
                          onPressed: () => _confirmDelete(existing),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: wiseScreenPadding(
                context,
                top: WiseDimens.spaceMd,
                bottom: WiseDimens.spaceLg + bottomInset,
              ),
              child: WisePrimaryButton(
                key: const ValueKey('workout_edit_save'),
                text: AppStrings.workoutBtnSave,
                expand: true,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
