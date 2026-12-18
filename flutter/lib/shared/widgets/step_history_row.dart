import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../core/strings.dart';
import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/format_utils.dart';
import '../../features/steps/domain/daily_steps.dart';

/// Human-readable source label for a step record.
String stepSourceLabel(String? source) {
  return switch (source) {
    DailySteps.sourceSensor => AppStrings.stepsSourceSensor,
    DailySteps.sourceSensorAdjusted => AppStrings.stepsSourceAdjusted,
    _ => AppStrings.stepsSourceManual,
  };
}

/// One day's step total with a readable source label; shared by Progress and
/// Steps. [selected] highlights the day currently shown in the hero card.
class StepHistoryRow extends StatelessWidget {
  const StepHistoryRow({
    super.key,
    required this.record,
    required this.onTap,
    this.rowKey,
    this.selected = false,
  });

  final DailySteps record;
  final VoidCallback onTap;
  final Key? rowKey;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final date = DateUtils.formatForDisplay(record.activityDate);
    final source = stepSourceLabel(record.source);
    final steps = FormatUtils.intText(record.steps);
    final description = AppStrings.stepsHistoryRowDescription(
      date,
      source,
      steps,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: description,
      child: Material(
        color: selected ? WiseColors.surfaceRaised : WiseColors.transparent,
        borderRadius: BorderRadius.circular(WiseDimens.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: rowKey,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: WiseDimens.rowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WiseDimens.spaceMd,
                vertical: WiseDimens.spaceMd,
              ),
              child: ExcludeSemantics(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(date, style: WiseType.bodyStrong),
                          const SizedBox(height: WiseDimens.spaceXxs),
                          Text(source, style: WiseType.caption),
                        ],
                      ),
                    ),
                    const SizedBox(width: WiseDimens.spaceMd),
                    Text(
                      steps,
                      style: WiseType.metricLarge.copyWith(
                        color: selected
                            ? WiseColors.accent
                            : WiseColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
