package io.github.praneetx.motionfit.adapters;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.exercises.Exercise;
import io.github.praneetx.motionfit.exercises.ExerciseCatalog;

import java.util.ArrayList;
import java.util.List;

/**
 * RecyclerView adapter for the exercise picker: name plus a
 * "body part · target · equipment" caption. Tapping a row selects it.
 */
public class ExerciseAdapter extends RecyclerView.Adapter<ExerciseAdapter.ExerciseViewHolder> {

    /** Callbacks the hosting Activity implements. */
    public interface Listener {
        void onExerciseSelected(Exercise exercise);
    }

    private final List<Exercise> items = new ArrayList<>();
    private final Listener listener;

    public ExerciseAdapter(Listener listener) {
        this.listener = listener;
    }

    public void setItems(List<Exercise> newItems) {
        items.clear();
        if (newItems != null) {
            items.addAll(newItems);
        }
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public ExerciseViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext())
                .inflate(R.layout.item_exercise, parent, false);
        return new ExerciseViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ExerciseViewHolder holder, int position) {
        holder.bind(items.get(position));
    }

    @Override
    public int getItemCount() {
        return items.size();
    }

    /** Joins the non-empty display fields with a separator dot. */
    private static String metaFor(Exercise exercise) {
        StringBuilder meta = new StringBuilder();
        appendPretty(meta, exercise.getBodyPart());
        appendPretty(meta, exercise.getTarget());
        appendPretty(meta, exercise.getEquipment());
        return meta.toString();
    }

    private static void appendPretty(StringBuilder meta, String value) {
        String pretty = ExerciseCatalog.pretty(value);
        if (pretty.isEmpty()) {
            return;
        }
        if (meta.length() > 0) {
            meta.append(" · ");
        }
        meta.append(pretty);
    }

    final class ExerciseViewHolder extends RecyclerView.ViewHolder {

        private final View row;
        private final TextView nameView;
        private final TextView metaView;

        ExerciseViewHolder(@NonNull View itemView) {
            super(itemView);
            row = itemView.findViewById(R.id.itemExerciseRow);
            nameView = itemView.findViewById(R.id.itemExerciseName);
            metaView = itemView.findViewById(R.id.itemExerciseMeta);
        }

        void bind(final Exercise exercise) {
            nameView.setText(exercise.getName());
            String meta = metaFor(exercise);
            metaView.setText(meta);
            metaView.setVisibility(meta.isEmpty() ? View.GONE : View.VISIBLE);
            row.setOnClickListener(v -> {
                if (listener != null) {
                    listener.onExerciseSelected(exercise);
                }
            });
        }
    }
}
