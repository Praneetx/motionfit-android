package io.github.praneetx.motionfit.adapters;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import androidx.recyclerview.widget.RecyclerView;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.models.DailySteps;
import io.github.praneetx.motionfit.utils.DateUtils;
import io.github.praneetx.motionfit.utils.FormatUtils;

import java.util.ArrayList;
import java.util.List;

/**
 * RecyclerView adapter for the historical list of daily step totals. The
 * selected day is drawn on a raised row with an accent value.
 */
public class StepHistoryAdapter extends RecyclerView.Adapter<StepHistoryAdapter.StepViewHolder> {

    public interface Listener {
        void onStepRecordSelected(DailySteps record);
    }

    private final List<DailySteps> items = new ArrayList<>();
    private final Listener listener;
    private String selectedDate;

    public StepHistoryAdapter(Listener listener) {
        this.listener = listener;
    }

    public void setSelectedDate(String isoDate) {
        if (isoDate != null ? isoDate.equals(selectedDate) : selectedDate == null) {
            return;
        }
        this.selectedDate = isoDate;
        notifyDataSetChanged();
    }

    public void setItems(List<DailySteps> newItems) {
        items.clear();
        if (newItems != null) {
            items.addAll(newItems);
        }
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public StepViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext())
                .inflate(R.layout.item_step_history, parent, false);
        return new StepViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull StepViewHolder holder, int position) {
        holder.bind(items.get(position), position);
    }

    @Override
    public int getItemCount() {
        return items.size();
    }

    final class StepViewHolder extends RecyclerView.ViewHolder {

        private final LinearLayout row;
        private final TextView dateView;
        private final TextView sourceView;
        private final TextView stepsView;
        private final View divider;

        StepViewHolder(@NonNull View itemView) {
            super(itemView);
            row = itemView.findViewById(R.id.stepItemRow);
            dateView = itemView.findViewById(R.id.stepItemDate);
            sourceView = itemView.findViewById(R.id.stepItemSource);
            stepsView = itemView.findViewById(R.id.stepItemSteps);
            divider = itemView.findViewById(R.id.stepItemDivider);
        }

        void bind(final DailySteps record, int position) {
            Context context = itemView.getContext();
            String date = DateUtils.formatForDisplay(record.getActivityDate());
            int sourceRes;
            if (DailySteps.SOURCE_SENSOR.equals(record.getSource())) {
                sourceRes = R.string.steps_source_sensor;
            } else if (DailySteps.SOURCE_SENSOR_ADJUSTED.equals(record.getSource())) {
                sourceRes = R.string.steps_source_adjusted;
            } else {
                sourceRes = R.string.steps_source_manual;
            }
            String steps = FormatUtils.intText(record.getSteps());
            boolean selected = record.getActivityDate() != null
                    && record.getActivityDate().equals(selectedDate);

            row.setBackgroundResource(selected ? R.drawable.bg_row_workout : 0);
            stepsView.setTextColor(ContextCompat.getColor(
                    context, selected ? R.color.accent : R.color.chalk));

            dateView.setText(date);
            sourceView.setText(sourceRes);
            stepsView.setText(steps);
            divider.setVisibility(position < getItemCount() - 1 ? View.VISIBLE : View.GONE);
            itemView.setContentDescription(context.getString(
                    R.string.steps_history_row_description,
                    date,
                    context.getString(sourceRes),
                    steps));

            row.setOnClickListener(v -> {
                if (listener != null) {
                    listener.onStepRecordSelected(record);
                }
            });
        }
    }
}
