package io.github.praneetx.motionfit.activities;

import android.app.DatePickerDialog;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.ImageButton;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import androidx.annotation.Nullable;
import androidx.appcompat.app.AppCompatActivity;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.exercises.Exercise;
import io.github.praneetx.motionfit.exercises.ExerciseCatalog;
import io.github.praneetx.motionfit.models.Workout;
import io.github.praneetx.motionfit.repositories.WorkoutRepository;
import io.github.praneetx.motionfit.utils.DateUtils;
import io.github.praneetx.motionfit.utils.FormatUtils;
import io.github.praneetx.motionfit.utils.OperationResult;
import io.github.praneetx.motionfit.utils.ValidationUtils;
import com.google.android.material.button.MaterialButton;
import com.google.android.material.dialog.MaterialAlertDialogBuilder;
import com.google.android.material.textfield.TextInputEditText;

import java.time.LocalDate;
import java.util.List;
import java.util.Locale;

/**
 * Add or edit a single workout. The same screen handles "details" by showing an
 * existing record in full, so there is no separate screen to maintain.
 *
 * <p>Strength Training workouts can additionally name one exercise from the
 * bundled library; other categories hide the exercise field.</p>
 */
public class WorkoutEditActivity extends AppCompatActivity {

    public static final String EXTRA_WORKOUT_ID = "extra_workout_id";
    public static final String EXTRA_DATE = "extra_date";

    private static final int REQUEST_PICK_EXERCISE = 41;
    private static final int MAX_NOTES_LENGTH = 500;
    private static final String STRENGTH_TRAINING_KEY = "strength training";

    private WorkoutRepository workoutRepository;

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
    private View exerciseSection;
    private MaterialButton chooseExerciseButton;
    private ImageButton clearExerciseButton;
    private View exerciseStepsCard;
    private TextView exerciseStepsText;
    private String selectedExerciseId;
    private String selectedExerciseName;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_workout_edit);

        workoutRepository = new WorkoutRepository(this);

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
        exerciseSection = findViewById(R.id.exerciseSection);
        chooseExerciseButton = findViewById(R.id.btnChooseExercise);
        clearExerciseButton = findViewById(R.id.btnClearExercise);
        exerciseStepsCard = findViewById(R.id.exerciseStepsCard);
        exerciseStepsText = findViewById(R.id.exerciseStepsText);

        setUpTypeSpinner();

        findViewById(R.id.btnBack).setOnClickListener(v -> finish());
        dateButton.setOnClickListener(v -> showDatePicker());
        findViewById(R.id.btnSaveWorkout).setOnClickListener(v -> save());
        deleteButton.setOnClickListener(v -> confirmDelete());
        chooseExerciseButton.setOnClickListener(v -> launchExercisePicker());
        clearExerciseButton.setOnClickListener(v -> {
            selectedExerciseId = null;
            selectedExerciseName = null;
            refreshExerciseUi();
        });
        // The exercise field only applies to Strength Training.
        typeSpinner.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int position, long id) {
                handleTypeChanged();
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) {
            }
        });

        if (workoutId > 0L) {
            loadExistingWorkout();
        } else {
            titleView.setText(R.string.title_add_workout);
            deleteButton.setVisibility(View.GONE);
            updateDateButton();
        }
    }

    private void setUpTypeSpinner() {
        ArrayAdapter<String> adapter = new ArrayAdapter<>(
                this, R.layout.item_spinner, Workout.TYPES);
        adapter.setDropDownViewResource(R.layout.item_spinner_dropdown);
        typeSpinner.setAdapter(adapter);
    }

    private void loadExistingWorkout() {
        existingWorkout = workoutRepository.getById(workoutId);
        if (existingWorkout == null) {
            Toast.makeText(this, R.string.workout_missing, Toast.LENGTH_LONG).show();
            finish();
            return;
        }
        titleView.setText(R.string.title_edit_workout);
        deleteButton.setVisibility(View.VISIBLE);

        selectedDate = existingWorkout.getWorkoutDate();
        selectType(existingWorkout.getWorkoutType());
        selectedExerciseId = existingWorkout.getExerciseId();
        selectedExerciseName = existingWorkout.getExerciseName();
        durationInput.setText(String.valueOf(existingWorkout.getDurationMinutes()));
        if (existingWorkout.getNotes() != null) {
            notesInput.setText(existingWorkout.getNotes());
        }
        updateDateButton();
        showMetaCaption();
        showRecordedRunMetrics();
        refreshExerciseUi();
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

    // ------------------------------------------------------------------
    // Exercise picker (Strength Training only)
    // ------------------------------------------------------------------

    private String getSelectedType() {
        Object selected = typeSpinner.getSelectedItem();
        return selected == null ? null : selected.toString();
    }

    private static boolean isStrengthTraining(String type) {
        return type != null
                && type.trim().toLowerCase(Locale.ROOT).equals(STRENGTH_TRAINING_KEY);
    }

    /** Shows the exercise field only for Strength Training, clearing it otherwise. */
    private void handleTypeChanged() {
        boolean strength = isStrengthTraining(getSelectedType());
        exerciseSection.setVisibility(strength ? View.VISIBLE : View.GONE);
        if (!strength) {
            selectedExerciseId = null;
            selectedExerciseName = null;
        }
        refreshExerciseUi();
    }

    private void launchExercisePicker() {
        startActivityForResult(
                new Intent(this, ExercisePickerActivity.class), REQUEST_PICK_EXERCISE);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, @Nullable Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == REQUEST_PICK_EXERCISE && resultCode == RESULT_OK && data != null) {
            selectedExerciseId = data.getStringExtra(ExercisePickerActivity.EXTRA_EXERCISE_ID);
            selectedExerciseName = data.getStringExtra(ExercisePickerActivity.EXTRA_EXERCISE_NAME);
            refreshExerciseUi();
        }
    }

    /** Updates the choose/clear controls and the how-to steps card. */
    private void refreshExerciseUi() {
        boolean hasExercise = selectedExerciseName != null
                && !selectedExerciseName.trim().isEmpty();
        chooseExerciseButton.setText(hasExercise
                ? selectedExerciseName
                : getString(R.string.exercise_choose));
        clearExerciseButton.setVisibility(hasExercise ? View.VISIBLE : View.GONE);
        showExerciseSteps();
    }

    /** Loads the steps for the selected exercise off the main thread. */
    private void showExerciseSteps() {
        final String requestedId = selectedExerciseId;
        if (requestedId == null || requestedId.trim().isEmpty()) {
            exerciseStepsCard.setVisibility(View.GONE);
            exerciseStepsText.setText("");
            return;
        }
        ExerciseCatalog.loadAsync(this, new ExerciseCatalog.LoadCallback() {
            @Override
            public void onLoaded(ExerciseCatalog catalog) {
                if (!requestedId.equals(selectedExerciseId)) {
                    return; // the user picked something else meanwhile
                }
                Exercise exercise = catalog.getById(requestedId);
                if (exercise == null || exercise.getSteps().isEmpty()) {
                    exerciseStepsCard.setVisibility(View.GONE);
                    exerciseStepsText.setText("");
                } else {
                    exerciseStepsText.setText(numberedSteps(exercise.getSteps()));
                    exerciseStepsCard.setVisibility(View.VISIBLE);
                }
            }

            @Override
            public void onError() {
                if (!requestedId.equals(selectedExerciseId)) {
                    return;
                }
                exerciseStepsCard.setVisibility(View.GONE);
            }
        });
    }

    private static String numberedSteps(List<String> steps) {
        StringBuilder text = new StringBuilder();
        for (int i = 0; i < steps.size(); i++) {
            if (text.length() > 0) {
                text.append('\n');
            }
            text.append(i + 1).append(". ").append(steps.get(i));
        }
        return text.toString();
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

        if (isStrengthTraining(selectedType.toString())) {
            workout.setExerciseId(selectedExerciseId);
            workout.setExerciseName(selectedExerciseName);
        }

        boolean isUpdate = existingWorkout != null;
        if (isUpdate && existingWorkout.getDurationSeconds() != null) {
            // Keep the exact recorded values while the whole-minute field is
            // unchanged. A real minute edit becomes the new exact duration.
            workout.setDurationSeconds(parsedDuration.value == existingWorkout.getDurationMinutes()
                    ? existingWorkout.getDurationSeconds()
                    : parsedDuration.value * 60);
            workout.setStepCount(existingWorkout.getStepCount());
        }

        OperationResult result;
        if (isUpdate) {
            workout.setId(existingWorkout.getId());
            result = workoutRepository.update(workout);
        } else {
            result = workoutRepository.insert(workout);
        }

        if (result.isSuccess()) {
            Toast.makeText(this,
                    isUpdate ? R.string.workout_updated : R.string.workout_saved,
                    Toast.LENGTH_SHORT).show();
            finish();
        } else {
            Toast.makeText(this, result.getMessage(), Toast.LENGTH_LONG).show();
        }
    }

    private void confirmDelete() {
        if (existingWorkout == null) {
            return;
        }
        new MaterialAlertDialogBuilder(this, R.style.Theme_Motionfit_Dialog_Destructive)
                .setTitle(R.string.workout_delete_title)
                .setMessage(R.string.workout_delete_message)
                .setNegativeButton(R.string.action_cancel, null)
                .setPositiveButton(R.string.action_delete, (dialog, which) -> {
                    OperationResult result = workoutRepository.delete(existingWorkout.getId());
                    if (result.isSuccess()) {
                        Toast.makeText(this, R.string.workout_deleted, Toast.LENGTH_SHORT).show();
                        finish();
                    } else {
                        Toast.makeText(this, result.getMessage(), Toast.LENGTH_LONG).show();
                    }
                })
                .show();
    }
}
