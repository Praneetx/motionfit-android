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

  @override
  Widget build(BuildContext context) {
    final displayDate = DateUtils.formatForDisplay(workout.workoutDate);
    final type = workout.workoutType ?? '';
    final meta = _meta();
    final rawNotes = workout.notes;
    final note = rawNotes != null && rawNotes.trim().isNotEmpty ? rawNotes : null;

    return Material(
      color: WiseColors.canvas,
      borderRadius: BorderRadius.circular(WiseDimens.radiusXl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: rowKey,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WiseDimens.rowHeight),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              WiseDimens.spaceLg,
              WiseDimens.spaceMd,
              onDelete != null ? WiseDimens.spaceXs : WiseDimens.spaceLg,
              WiseDimens.spaceMd,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        type,
                        style: WiseType.bodyStrong.copyWith(fontSize: 18),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        meta,
                        style: WiseType.caption.copyWith(
                          color: WiseColors.body,
                        ),
                        maxLines: 1,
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
                  const SizedBox(width: WiseDimens.spaceSm),
                  Semantics(
                    button: true,
                    label: AppStrings.workoutDeleteActionDescription(
                      type,
                      displayDate,
                    ),
                    child: InkWell(
                      key: deleteKey,
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(
                        WiseDimens.radiusMd,
                      ),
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
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
