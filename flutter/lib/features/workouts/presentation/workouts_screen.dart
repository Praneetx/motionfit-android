import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/resume_listener.dart';
import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/toast.dart';
import '../../../shared/navigation/nav_return_notifier.dart';
import '../../../shared/navigation/top_destination.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_form_fields.dart';
import '../../../shared/widgets/workout_row.dart';
import '../domain/workout.dart';
import 'workouts_controller.dart';
import 'workouts_state.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({
    super.key,
    required this.onAddWorkout,
    required this.onOpenWorkout,
    required this.onSelectTab,
  });

  final VoidCallback onAddWorkout;
  final ValueChanged<int> onOpenWorkout;
  final ValueChanged<TopDestination> onSelectTab;

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  String _activeFilter = '';
  late final NavReturnNotifier _navReturn;

  @override
  void initState() {
    super.initState();
    _navReturn = ref.read(navReturnProvider)..addListener(_onReturned);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref
          .read(workoutsControllerProvider.notifier)
          .load(_activeFilter.isEmpty ? null : _activeFilter);
    });
  }

  @override
  void dispose() {
    _navReturn.removeListener(_onReturned);
    super.dispose();
  }

  void _onReturned() {
    if (mounted) {
      ref.read(workoutsControllerProvider.notifier).reload();
    }
  }

  void _onResume() {
    ref.read(workoutsControllerProvider.notifier).reload();
  }

  void _onFilterChange(String value) {
    setState(() => _activeFilter = value);
    ref
        .read(workoutsControllerProvider.notifier)
        .load(value.isEmpty ? null : value);
  }

  Future<void> _confirmDelete(Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: WiseColors.canvas,
        title: const Text(AppStrings.workoutDeleteTitle),
        content: const Text(AppStrings.workoutDeleteMessage),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('workouts_delete_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              AppStrings.actionCancel,
              style: TextStyle(color: WiseColors.ink),
            ),
          ),
          TextButton(
            key: const ValueKey<String>('workouts_delete_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              AppStrings.actionDelete,
              style: TextStyle(color: WiseColors.negativeDeep),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final result = await ref
        .read(workoutsControllerProvider.notifier)
        .deleteWorkout(workout.id);
    if (!mounted) {
      return;
    }
    if (!result.isSuccess) {
      showToast(
        context,
        result.message ?? AppStrings.workoutDeleteFailed,
        long: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutsControllerProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final allTypesLabel = AppStrings.workoutsFilterAll;
    final filterValues = <String>['', ...Workout.types];
    final filterLabels = <String>[
      for (final value in filterValues) value.isEmpty ? allTypesLabel : value,
    ];
    final selectedIndex = filterValues.indexOf(_activeFilter);
    final selectedLabel = filterLabels[selectedIndex >= 0 ? selectedIndex : 0];
    final listBottomPadding =
        WiseDimens.navContentPadding + bottomInset + WiseDimens.spaceMd;
    return ResumeListener(
      onResume: _onResume,
      child: Scaffold(
        backgroundColor: WiseColors.canvasSoft,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: WiseDimens.screenMargin,
                    right: WiseDimens.screenMargin,
                    top: WiseDimens.spaceXl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              AppStrings.titleWorkouts,
                              key: const ValueKey<String>('workouts_title'),
                              style: WiseType.screenTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            key: const ValueKey<String>('workouts_add'),
                            onPressed: widget.onAddWorkout,
                            icon: const Icon(
                              Icons.add,
                              color: WiseColors.ink,
                              semanticLabel: AppStrings.actionAdd,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: WiseDimens.spaceLg),
                      WiseDropdownField(
                        label: AppStrings.workoutTypeLabel,
                        value: selectedLabel,
                        options: filterLabels,
                        fieldKey: const ValueKey<String>('workouts_filter'),
                        onSelect: (String label) {
                          final index = filterLabels.indexOf(label);
                          if (index >= 0) {
                            _onFilterChange(filterValues[index]);
                          }
                        },
                      ),
                      const SizedBox(height: WiseDimens.spaceLg),
                      Expanded(
                        child: _WorkoutsBody(
                          state: state,
                          onRetry: () => ref
                              .read(workoutsControllerProvider.notifier)
                              .reload(),
                          onAddWorkout: widget.onAddWorkout,
                          onOpenWorkout: widget.onOpenWorkout,
                          onDeleteWorkout: _confirmDelete,
                          listBottomPadding: listBottomPadding,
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
                  selected: TopDestination.workouts,
                  onSelect: widget.onSelectTab,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutsBody extends StatelessWidget {
  const _WorkoutsBody({
    required this.state,
    required this.onRetry,
    required this.onAddWorkout,
    required this.onOpenWorkout,
    required this.onDeleteWorkout,
    required this.listBottomPadding,
  });

  final WorkoutsState state;
  final VoidCallback onRetry;
  final VoidCallback onAddWorkout;
  final ValueChanged<int> onOpenWorkout;
  final ValueChanged<Workout> onDeleteWorkout;
  final double listBottomPadding;

  @override
  Widget build(BuildContext context) {
    if (state.errorMessage != null) {
      return Align(
        alignment: Alignment.topCenter,
        child: WiseCard(
          key: const ValueKey<String>('workouts_error_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(AppStrings.workoutsErrorTitle, style: WiseType.sectionTitle),
              Padding(
                padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                child: Text(state.errorMessage!, style: WiseType.secondary),
              ),
              Padding(
                padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                child: WisePrimaryButton(
                  key: const ValueKey<String>('workouts_retry'),
                  text: AppStrings.actionRetry,
                  onPressed: onRetry,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (state.loading && state.workouts.isEmpty) {
      return const SizedBox(
        width: double.infinity,
        height: 240,
        child: Center(
          child: CircularProgressIndicator(
            color: WiseColors.ink,
            strokeWidth: 3,
          ),
        ),
      );
    }
    return SizedBox.expand(
      child: WiseCard(
        key: const ValueKey<String>('workouts_list_card'),
        child: state.workouts.isEmpty
            ? Column(
                key: const ValueKey<String>('workouts_empty'),
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                    child: Text(
                      AppStrings.workoutsEmpty,
                      style: WiseType.secondary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: WiseDimens.spaceLg,
                    ),
                    child: WisePrimaryButton(
                      key: const ValueKey<String>('workouts_empty_add'),
                      text: AppStrings.actionAddWorkout,
                      onPressed: onAddWorkout,
                    ),
                  ),
                ],
              )
            : ListView(
                padding: EdgeInsets.only(bottom: listBottomPadding),
                children: <Widget>[
                  for (final workout in state.workouts) ...<Widget>[
                    WorkoutRow(
                      workout: workout,
                      rowKey: ValueKey<String>('workouts_row_${workout.id}'),
                      deleteKey: ValueKey<String>(
                        'workouts_delete_${workout.id}',
                      ),
                      onTap: () => onOpenWorkout(workout.id),
                      onDelete: () => onDeleteWorkout(workout),
                    ),
                    const SizedBox(height: WiseDimens.spaceSm),
                  ],
                ],
              ),
      ),
    );
  }
}
