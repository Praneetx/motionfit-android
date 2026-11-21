package io.github.praneetx.motionfit.activities;

import android.app.DatePickerDialog;
import android.os.Bundle;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import androidx.lifecycle.ViewModelProvider;

import dagger.hilt.android.AndroidEntryPoint;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.models.Workout;
import io.github.praneetx.motionfit.utils.DateUtils;
import io.github.praneetx.motionfit.utils.FormatUtils;
import io.github.praneetx.motionfit.utils.ValidationUtils;
import io.github.praneetx.motionfit.viewmodels.WorkoutEditViewModel;
import com.google.android.material.button.MaterialButton;
import com.google.android.material.dialog.MaterialAlertDialogBuilder;
import com.google.android.material.textfield.TextInputEditText;

import java.time.LocalDate;

/**
 * Add or edit a single workout. The same screen handles "details" by showing an
 * existing record in full, so there is no separate screen to maintain.
 */
@AndroidEntryPoint
public class WorkoutEditActivity extends BaseActivity {

    public static final String EXTRA_WORKOUT_ID = "extra_workout_id";
    public static final String EXTRA_DATE = "extra_date";

    private static final int MAX_NOTES_LENGTH = 500;

    private WorkoutEditViewModel viewModel;

    private long workoutId;
    private String selectedDate;
    private Workout existingWorkout;

    private TextView titleView;
    private Spinner typeSpinner;
    private MaterialButton dateButton;
    private TextInputEditText durationInput;
    private TextInputEditText notesInput;
    private MaterialButton deleteButton;
    private TextView metaCaptionView;
    private View recordedRunCard;
    private TextView recordedDurationValue;
    private TextView recordedStepsValue;

    /** The stored workout is written into the form exactly once per instance. */
    private boolean populated;
    private boolean missingHandled;
    private boolean deleteInFlight;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_workout_edit);

        viewModel = new ViewModelProvider(this).get(WorkoutEditViewModel.class);
        viewModel.getStateLiveData().observe(this, this::renderState);
        viewModel.getEvent().observe(this, result -> {
            viewModel.consumeEvent();
            if (result == null) {
                return;
            }
            boolean deleting = deleteInFlight;
            deleteInFlight = false;
            if (!result.isSuccess()) {
                Toast.makeText(this, result.getMessage(), Toast.LENGTH_LONG).show();
                return;
            }
            if (deleting) {
                finish();
            } else {
                Toast.makeText(this,
                        existingWorkout != null ? R.string.workout_updated : R.string.workout_saved,
                        Toast.LENGTH_SHORT).show();
                finish();
            }
        });

        workoutId = getIntent().getLongExtra(EXTRA_WORKOUT_ID, 0L);
        String requestedDate = getIntent().getStringExtra(EXTRA_DATE);
        selectedDate = DateUtils.isValidIsoDate(requestedDate) ? requestedDate : DateUtils.todayIso();

        titleView = findViewById(R.id.editTitle);
        typeSpinner = findViewById(R.id.workoutTypeSpinner);
        dateButton = findViewById(R.id.btnPickDate);
        durationInput = findViewById(R.id.durationInput);
        notesInput = findViewById(R.id.notesInput);
        deleteButton = findViewById(R.id.btnDeleteWorkout);
        metaCaptionView = findViewById(R.id.editMetaCaption);
        recordedRunCard = findViewById(R.id.recordedRunCard);
        recordedDurationValue = findViewById(R.id.recordedDurationValue);
        recordedStepsValue = findViewById(R.id.recordedStepsValue);

        setUpTypeSpinner();

        findViewById(R.id.btnBack).setOnClickListener(v -> finish());
        dateButton.setOnClickListener(v -> showDatePicker());
        findViewById(R.id.btnSaveWorkout).setOnClickListener(v -> save());
        deleteButton.setOnClickListener(v -> confirmDelete());

        if (workoutId > 0L) {
            viewModel.load(workoutId);
        } else {
            titleView.setText(R.string.title_add_workout);
            deleteButton.setVisibility(View.GONE);
            updateDateButton();
        }
    }

    private void setUpTypeSpinner() {
        ArrayAdapter<String> adapter = new ArrayAdapter<>(
                this, android.R.layout.simple_spinner_item, Workout.TYPES);
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);
        typeSpinner.setAdapter(adapter);
    }

    private void renderState(WorkoutEditViewModel.UiState state) {
        if (populated || state.getLoading()) {
            return;
        }
        if (state.getMissing()) {
            if (!missingHandled) {
                missingHandled = true;
                Toast.makeText(this, R.string.workout_missing, Toast.LENGTH_LONG).show();
                finish();
            }
            return;
        }
        Workout workout = state.getWorkout();
        if (workout == null) {
            return;
        }
        populated = true;
        existingWorkout = workout;
        titleView.setText(R.string.title_edit_workout);
        deleteButton.setVisibility(View.VISIBLE);

        selectedDate = workout.getWorkoutDate();
        selectType(workout.getWorkoutType());
        durationInput.setText(String.valueOf(workout.getDurationMinutes()));
        if (workout.getNotes() != null) {
            notesInput.setText(workout.getNotes());
        }
        updateDateButton();
        showMetaCaption();
        showRecordedRunMetrics();
    }

    /**
     * Running workouts carry exact seconds and a read-only step count. Show both
     * in the details view so editing notes/date does not hide what was recorded.
     */
    private void showRecordedRunMetrics() {
        if (recordedRunCard == null || existingWorkout == null
                || existingWorkout.getDurationSeconds() == null) {
            if (recordedRunCard != null) {
                recordedRunCard.setVisibility(View.GONE);
            }
            return;
        }

        recordedDurationValue.setText(FormatUtils.clockText(
                existingWorkout.getDurationSeconds() * 1000L));
        Integer steps = existingWorkout.getStepCount();
        recordedStepsValue.setText(steps == null
                ? getString(R.string.workout_recorded_steps_unavailable)
                : FormatUtils.intText(steps));
        recordedRunCard.setVisibility(View.VISIBLE);
    }

    /** Shows the "Added / Updated" caption for an existing workout (details view). */
    private void showMetaCaption() {
        if (metaCaptionView == null || existingWorkout == null) {
            return;
        }
        String created = formatTimestamp(existingWorkout.getCreatedAt());
        String caption = getString(R.string.workout_added, created);
        String updated = formatTimestamp(existingWorkout.getUpdatedAt());
        if (updated != null && !updated.equals(created)) {
            caption = caption + "   " + getString(R.string.workout_updated_at, updated);
        }
        metaCaptionView.setText(caption);
        metaCaptionView.setVisibility(View.VISIBLE);
    }

    /** Formats a stored YYYY-MM-DDTHH:mm:ss timestamp for display. */
    private String formatTimestamp(String iso) {
        if (iso == null || iso.trim().isEmpty()) {
            return "-";
        }
        try {
            return java.time.LocalDateTime.parse(iso, DateUtils.TIMESTAMP)
                    .format(java.time.format.DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm"));
        } catch (RuntimeException e) {
            return iso;
        }
    }

    private void selectType(String type) {
        if (type == null) {
            return;
        }
        for (int i = 0; i < Workout.TYPES.length; i++) {
            if (Workout.TYPES[i].equals(type)) {
                typeSpinner.setSelection(i);
                return;
            }
        }
    }

    private void updateDateButton() {
        dateButton.setText(DateUtils.formatForDisplay(selectedDate));
    }

    private void showDatePicker() {
        LocalDate current = DateUtils.parseIsoDate(selectedDate);
        new DatePickerDialog(this, (view, year, month, dayOfMonth) -> {
            selectedDate = LocalDate.of(year, month + 1, dayOfMonth).format(DateUtils.ISO_DATE);
            updateDateButton();
        }, current.getYear(), current.getMonthValue() - 1, current.getDayOfMonth()).show();
    }

    private void save() {
        // An edit must never turn into an insert while the record is still loading.
        if (workoutId > 0L && existingWorkout == null) {
            return;
        }
        Object selectedType = typeSpinner.getSelectedItem();
        if (selectedType == null) {
            Toast.makeText(this, R.string.workout_type_required, Toast.LENGTH_SHORT).show();
            return;
        }
        if (!DateUtils.isValidIsoDate(selectedDate)) {
            Toast.makeText(this, R.string.workout_date_invalid, Toast.LENGTH_SHORT).show();
            return;
        }

        String rawDuration = durationInput.getText() == null ? "" : durationInput.getText().toString();
        ValidationUtils.ParsedInt parsedDuration =
                ValidationUtils.parsePositive(rawDuration, ValidationUtils.MAX_MINUTES);
        if (!parsedDuration.isValid()) {
            durationInput.setError(getString(R.string.workout_duration_required));
            return;
        }

        String notes = notesInput.getText() == null ? null : notesInput.getText().toString().trim();
        if (notes != null && notes.length() > MAX_NOTES_LENGTH) {
            notesInput.setError(getString(R.string.workout_notes_too_long));
            return;
        }
        if (notes != null && notes.isEmpty()) {
            notes = null;
        }

        Workout workout = new Workout(
                selectedType.toString(), selectedDate, parsedDuration.value, notes);

        if (existingWorkout != null && existingWorkout.getDurationSeconds() != null) {
            // Keep the exact recorded values while the whole-minute field is
            // unchanged. A real minute edit becomes the new exact duration.
            workout.setDurationSeconds(parsedDuration.value == existingWorkout.getDurationMinutes()
                    ? existingWorkout.getDurationSeconds()
                    : parsedDuration.value * 60);
            workout.setStepCount(existingWorkout.getStepCount());
        }
        if (existingWorkout != null) {
            workout.setId(existingWorkout.getId());
        }

        viewModel.save(workout);
    }

    private void confirmDelete() {
        if (existingWorkout == null) {
            return;
        }
        new MaterialAlertDialogBuilder(this)
                .setTitle(R.string.workout_delete_title)
                .setMessage(R.string.workout_delete_message)
                .setNegativeButton(R.string.action_cancel, null)
                .setPositiveButton(R.string.action_delete, (dialog, which) -> {
                    deleteInFlight = true;
                    viewModel.delete(existingWorkout.getId());
                })
                .show();
    }
}
