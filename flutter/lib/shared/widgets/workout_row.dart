import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../core/strings.dart';
import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/format_utils.dart';
import '../../features/workouts/domain/workout.dart';

/// One workout row. Running records show the exact clock duration and recorded
/// steps; manual records keep whole-minute metadata. The row itself opens the
/// editor; deleting is a separate 48dp action.
class WorkoutRow extends StatelessWidget {
  const WorkoutRow({
    super.key,
    required this.workout,
    this.onTap,
    this.onDelete,
    this.rowKey,
    this.deleteKey,
  });

  final Workout workout;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Key? rowKey;
  final Key? deleteKey;

  String _meta() {
    final displayDate = DateUtils.formatForDisplay(workout.workoutDate);
    final exactSeconds = workout.durationSeconds;
    final stepCount = workout.stepCount;
    if (exactSeconds != null && stepCount != null) {
      return AppStrings.workoutRowMetaRunning(
        displayDate,
        FormatUtils.clockText(exactSeconds * 1000),
        FormatUtils.intText(stepCount),
      );
    }
    if (exactSeconds != null) {
      return AppStrings.workoutRowMetaRunningNoSteps(
        displayDate,
        FormatUtils.clockText(exactSeconds * 1000),
      );
    }
    return AppStrings.workoutRowMeta(
      displayDate,
      AppStrings.workoutDurationValue(workout.durationMinutes),
    );
  }

  (IconData, Color) _typeStyle(String type) {
    return switch (type) {
      'Running' => (Icons.directions_run_rounded, WiseColors.minutes),
      'Walking' => (Icons.directions_walk_rounded, WiseColors.accent),
      'Yoga' => (Icons.self_improvement_rounded, WiseColors.positive),
      'Strength Training' => (Icons.fitness_center_rounded, WiseColors.count),
      'Stretching' => (Icons.accessibility_new_rounded, WiseColors.positive),
      'Cycling' => (Icons.pedal_bike_rounded, WiseColors.count),
      _ => (Icons.bolt_rounded, WiseColors.accent),
    };
  }

  @override
  Widget build(BuildContext context) {
    final displayDate = DateUtils.formatForDisplay(workout.workoutDate);
    final type = workout.workoutType ?? '';
    final meta = _meta();
    final rawNotes = workout.notes;
    final note = rawNotes != null && rawNotes.trim().isNotEmpty
        ? rawNotes
        : null;
    final (icon, accent) = _typeStyle(type);

    return Material(
      color: WiseColors.surfaceRaised,
      borderRadius: BorderRadius.circular(WiseDimens.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: rowKey,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WiseDimens.rowHeight),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              WiseDimens.spaceMd,
              WiseDimens.spaceMd,
              onDelete != null ? WiseDimens.spaceXs : WiseDimens.spaceLg,
              WiseDimens.spaceMd,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 22, color: accent),
                ),
                const SizedBox(width: WiseDimens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        type,
                        style: WiseType.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: WiseDimens.spaceXxs),
                      Text(
                        meta,
                        style: WiseType.caption.copyWith(
                          color: WiseColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (note != null)
                        Text(
                          note,
                          style: WiseType.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (onDelete != null) ...<Widget>[
                  const SizedBox(width: WiseDimens.spaceXs),
                  Semantics(
                    button: true,
                    label: AppStrings.workoutDeleteActionDescription(
                      type,
                      displayDate,
                    ),
                    child: Material(
                      color: WiseColors.negativeSoft,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: deleteKey,
                        onTap: onDelete,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: WiseDimens.touchMin,
                            minWidth: WiseDimens.touchMin,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: WiseDimens.spaceMd,
                            ),
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: ExcludeSemantics(
                                child: Text(
                                  AppStrings.actionDelete,
                                  style: WiseType.label.copyWith(
                                    color: WiseColors.negative,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
