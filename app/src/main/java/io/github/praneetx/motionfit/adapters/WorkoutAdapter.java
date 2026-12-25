package io.github.praneetx.motionfit.adapters;

import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

import androidx.annotation.ColorInt;
import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.ColorUtils;
import androidx.recyclerview.widget.RecyclerView;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.models.Workout;
import io.github.praneetx.motionfit.utils.DateUtils;
import io.github.praneetx.motionfit.utils.FormatUtils;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * RecyclerView adapter for workout rows (Night Track): a tinted type badge,
 * type + meta + optional notes, and an optional red Delete pill. The row itself
 * opens the editor; the dashboard "Recent" list hides the Delete pill.
 */
public class WorkoutAdapter extends RecyclerView.Adapter<WorkoutAdapter.WorkoutViewHolder> {

    /** Callbacks the hosting Activity implements. */
    public interface Listener {
        void onWorkoutSelected(Workout workout);

        void onWorkoutEdit(Workout workout);

        void onWorkoutDelete(Workout workout);
    }

    private final List<Workout> items = new ArrayList<>();
    private final Listener listener;
    private boolean showActions = true;

    public WorkoutAdapter(Listener listener) {
        this.listener = listener;
    }

    public void setItems(List<Workout> newItems) {
        items.clear();
        if (newItems != null) {
            items.addAll(newItems);
        }
        notifyDataSetChanged();
    }

    /** Shows or hides the per-row Delete pill (hidden on the dashboard Recent list). */
    public void setShowActions(boolean showActions) {
        this.showActions = showActions;
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public WorkoutViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext())
                .inflate(R.layout.item_workout, parent, false);
        return new WorkoutViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull WorkoutViewHolder holder, int position) {
        holder.bind(items.get(position));
    }

    @Override
    public int getItemCount() {
        return items.size();
    }

    private static int iconForType(String type) {
        String key = type == null ? "" : type.trim().toLowerCase(Locale.ROOT);
        switch (key) {
            case "running":
                return R.drawable.ic_run;
            case "walking":
                return R.drawable.ic_walk;
            case "yoga":
                return R.drawable.ic_yoga;
            case "strength training":
                return R.drawable.ic_dumbbell;
            case "stretching":
                return R.drawable.ic_stretching;
            case "cycling":
                return R.drawable.ic_cycling;
            default:
                return R.drawable.ic_bolt;
        }
    }

    @ColorInt
    private static int colorForType(Context context, String type) {
        String key = type == null ? "" : type.trim().toLowerCase(Locale.ROOT);
        switch (key) {
            case "running":
                return ContextCompat.getColor(context, R.color.ember_coral);
            case "yoga":
            case "stretching":
                return ContextCompat.getColor(context, R.color.signal_mint);
            case "strength training":
            case "cycling":
                return ContextCompat.getColor(context, R.color.lane_periwinkle);
            case "walking":
            default:
                return ContextCompat.getColor(context, R.color.accent);
        }
    }

    final class WorkoutViewHolder extends RecyclerView.ViewHolder {

        private final LinearLayout row;
        private final View badge;
        private final ImageView iconView;
        private final TextView typeView;
        private final TextView exerciseView;
        private final TextView metaView;
        private final TextView notesView;
        private final TextView deleteButton;

        WorkoutViewHolder(@NonNull View itemView) {
            super(itemView);
            row = itemView.findViewById(R.id.itemWorkoutRow);
            badge = itemView.findViewById(R.id.itemWorkoutBadge);
            iconView = itemView.findViewById(R.id.itemWorkoutIcon);
            typeView = itemView.findViewById(R.id.itemWorkoutType);
            exerciseView = itemView.findViewById(R.id.itemWorkoutExercise);
            metaView = itemView.findViewById(R.id.itemWorkoutMeta);
            notesView = itemView.findViewById(R.id.itemWorkoutNotes);
            deleteButton = itemView.findViewById(R.id.itemDelete);
        }

        void bind(final Workout workout) {
            Context context = itemView.getContext();
            typeView.setText(workout.getWorkoutType());
            bindExercise(workout.getExerciseName());

            int tone = colorForType(context, workout.getWorkoutType());
            GradientDrawable badgeBg = new GradientDrawable();
            badgeBg.setShape(GradientDrawable.OVAL);
            badgeBg.setColor(ColorUtils.setAlphaComponent(tone, 0x29));
            badge.setBackground(badgeBg);
            iconView.setImageResource(iconForType(workout.getWorkoutType()));
            iconView.setImageTintList(android.content.res.ColorStateList.valueOf(tone));

            String displayDate = DateUtils.formatForDisplay(workout.getWorkoutDate());
            Integer exactSeconds = workout.getDurationSeconds();
            if (exactSeconds != null) {
                String exactDuration = FormatUtils.clockText(exactSeconds * 1000L);
                Integer stepCount = workout.getStepCount();
                if (stepCount != null) {
                    metaView.setText(context.getString(
                            R.string.workout_row_meta_running,
                            displayDate,
                            exactDuration,
                            FormatUtils.intText(stepCount)));
                } else {
                    metaView.setText(context.getString(
                            R.string.workout_row_meta_running_no_steps,
                            displayDate,
                            exactDuration));
                }
            } else {
                String duration = context.getString(
                        R.string.workout_duration_value, workout.getDurationMinutes());
                metaView.setText(context.getString(
                        R.string.workout_row_meta, displayDate, duration));
            }

            row.setContentDescription(context.getString(
                    R.string.workout_edit_action_description,
                    workout.getWorkoutType(), displayDate));
            deleteButton.setContentDescription(context.getString(
                    R.string.workout_delete_action_description,
                    workout.getWorkoutType(), displayDate));

            String note = workout.getNotes();
            if (note == null || note.trim().isEmpty()) {
                notesView.setVisibility(View.GONE);
            } else {
                notesView.setText(note);
                notesView.setVisibility(View.VISIBLE);
            }

            deleteButton.setVisibility(showActions ? View.VISIBLE : View.GONE);
            float density = context.getResources().getDisplayMetrics().density;
            int padEnd = Math.round((showActions ? 4 : 16) * density);
            int padSide = Math.round(12 * density);
            row.setPaddingRelative(padSide, padSide, padEnd, padSide);

            row.setOnClickListener(v -> {
                if (listener != null) {
                    listener.onWorkoutSelected(workout);
                }
            });
            deleteButton.setOnClickListener(v -> {
                if (listener != null) {
                    listener.onWorkoutDelete(workout);
                }
            });
        }

        /** Shows the optional exercise name under the workout type. */
        private void bindExercise(String exerciseName) {
            if (exerciseName == null || exerciseName.trim().isEmpty()) {
                exerciseView.setVisibility(View.GONE);
                exerciseView.setText(null);
            } else {
                exerciseView.setText(exerciseName.trim());
                exerciseView.setVisibility(View.VISIBLE);
            }
        }
    }
}
