package io.github.praneetx.motionfit.activities;

import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.ViewGroup;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.Spinner;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import com.google.android.material.button.MaterialButton;
import com.google.android.material.textfield.TextInputEditText;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.adapters.ExerciseAdapter;
import io.github.praneetx.motionfit.exercises.Exercise;
import io.github.praneetx.motionfit.exercises.ExerciseCatalog;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Full-screen picker over the bundled exercise library. Search by name, filter
 * by body part (chips) and equipment (dropdown), tap a row to select. The
 * chosen id + name are returned to the caller via the activity result.
 */
public class ExercisePickerActivity extends AppCompatActivity {

    public static final String EXTRA_EXERCISE_ID = "extra_exercise_id";
    public static final String EXTRA_EXERCISE_NAME = "extra_exercise_name";

    private static final long SEARCH_DEBOUNCE_MS = 250;
    private static final int CHIP_PADDING_H_DP = 16;
    private static final int CHIP_MIN_HEIGHT_DP = 40;

    private final Handler searchHandler = new Handler(Looper.getMainLooper());
    private Runnable pendingSearch;

    private ExerciseCatalog catalog;
    private ExerciseAdapter adapter;
    private boolean catalogReady;

    /** {@code null} means the "All" chip. */
    private String selectedBodyPart;
    /** Raw dataset value; {@code null} means "Any equipment". */
    private String selectedEquipment;
    private String searchText = "";

    private TextInputEditText searchInput;
    private LinearLayout chipRow;
    private Spinner equipmentSpinner;
    private RecyclerView list;
    private ProgressBar progress;
    private View emptyGroup;
    private TextView emptyText;
    private MaterialButton retryButton;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_exercise_picker);

        searchInput = findViewById(R.id.exerciseSearchInput);
        chipRow = findViewById(R.id.exerciseChipRow);
        equipmentSpinner = findViewById(R.id.equipmentSpinner);
        list = findViewById(R.id.exerciseList);
        progress = findViewById(R.id.pickerProgress);
        emptyGroup = findViewById(R.id.pickerEmptyGroup);
        emptyText = findViewById(R.id.pickerEmptyText);
        retryButton = findViewById(R.id.btnRetryPicker);

        findViewById(R.id.btnPickerBack).setOnClickListener(v -> finish());
        retryButton.setOnClickListener(v -> loadCatalog());

        adapter = new ExerciseAdapter(this::returnSelection);
        list.setLayoutManager(new LinearLayoutManager(this));
        list.setAdapter(adapter);

        searchInput.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                searchText = s.toString();
                scheduleSearch();
            }

            @Override
            public void afterTextChanged(Editable s) {
            }
        });

        loadCatalog();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (pendingSearch != null) {
            searchHandler.removeCallbacks(pendingSearch);
        }
    }

    private void loadCatalog() {
        progress.setVisibility(View.VISIBLE);
        emptyGroup.setVisibility(View.GONE);
        retryButton.setVisibility(View.GONE);
        list.setVisibility(View.GONE);

        ExerciseCatalog.loadAsync(this, new ExerciseCatalog.LoadCallback() {
            @Override
            public void onLoaded(ExerciseCatalog loaded) {
                catalog = loaded;
                catalogReady = true;
                progress.setVisibility(View.GONE);
                buildChips();
                buildEquipmentSpinner();
                applyFilter();
            }

            @Override
            public void onError() {
                progress.setVisibility(View.GONE);
                emptyText.setText(R.string.exercise_catalog_error);
                emptyGroup.setVisibility(View.VISIBLE);
                retryButton.setVisibility(View.VISIBLE);
            }
        });
    }

    /** Debounced re-query while the user types. */
    private void scheduleSearch() {
        if (pendingSearch != null) {
            searchHandler.removeCallbacks(pendingSearch);
        }
        pendingSearch = this::applyFilter;
        searchHandler.postDelayed(pendingSearch, SEARCH_DEBOUNCE_MS);
    }

    private void buildChips() {
        List<String> parts = new ArrayList<>(catalog.bodyParts());
        Collections.sort(parts, String.CASE_INSENSITIVE_ORDER);
        chipRow.removeAllViews();
        addChip(getString(R.string.exercise_body_part_all), null);
        for (String part : parts) {
            addChip(ExerciseCatalog.pretty(part), part);
        }
        refreshChipStates();
    }

    private void addChip(String label, String value) {
        TextView chip = new TextView(this);
        chip.setText(label);
        chip.setGravity(android.view.Gravity.CENTER);
        float density = getResources().getDisplayMetrics().density;
        int paddingH = Math.round(CHIP_PADDING_H_DP * density);
        int minHeight = Math.round(CHIP_MIN_HEIGHT_DP * density);
        chip.setPaddingRelative(paddingH, 0, paddingH, 0);
        chip.setMinWidth(Math.round(getResources().getDimensionPixelSize(R.dimen.touch_min)));
        chip.setMinimumHeight(minHeight);
        chip.setOnClickListener(v -> {
            selectedBodyPart = value;
            refreshChipStates();
            applyFilter();
        });
        // Tag the raw value so refreshChipStates can tell "All" apart.
        chip.setTag(value);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT);
        params.rightMargin =
                Math.round(getResources().getDimension(R.dimen.spacing_sm));
        chipRow.addView(chip, params);
    }

    private void refreshChipStates() {
        float density = getResources().getDisplayMetrics().density;
        int paddingH = Math.round(CHIP_PADDING_H_DP * density);
        for (int i = 0; i < chipRow.getChildCount(); i++) {
            TextView chip = (TextView) chipRow.getChildAt(i);
            Object tag = chip.getTag();
            boolean selected = (tag == null && selectedBodyPart == null)
                    || (tag != null && tag.equals(selectedBodyPart));
            chip.setBackgroundResource(selected
                    ? R.drawable.bg_pill_mint
                    : R.drawable.bg_wise_input);
            chip.setTextColor(getColor(selected ? R.color.chalk : R.color.mist));
            chip.setPaddingRelative(paddingH, 0, paddingH, 0);
            chip.setMinimumHeight(Math.round(CHIP_MIN_HEIGHT_DP * density));
        }
    }

    private void buildEquipmentSpinner() {
        List<String> raw = new ArrayList<>(catalog.equipmentValues());
        Collections.sort(raw, String.CASE_INSENSITIVE_ORDER);
        List<String> display = new ArrayList<>();
        display.add(getString(R.string.exercise_equipment_any));
        for (String value : raw) {
            display.add(ExerciseCatalog.pretty(value));
        }

        ArrayAdapter<String> spinnerAdapter = new ArrayAdapter<>(
                this, R.layout.item_spinner, display);
        spinnerAdapter.setDropDownViewResource(R.layout.item_spinner_dropdown);
        equipmentSpinner.setAdapter(spinnerAdapter);
        equipmentSpinner.setSelection(0, false);
        equipmentSpinner.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int position, long id) {
                selectedEquipment = position == 0 ? null : raw.get(position - 1);
                applyFilter();
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) {
            }
        });
    }

    private void applyFilter() {
        if (!catalogReady) {
            return;
        }
        List<Exercise> results = catalog.query(searchText, selectedBodyPart, selectedEquipment);
        adapter.setItems(results);
        boolean empty = results.isEmpty();
        list.setVisibility(empty ? View.GONE : View.VISIBLE);
        emptyGroup.setVisibility(empty ? View.VISIBLE : View.GONE);
        retryButton.setVisibility(View.GONE);
        if (empty) {
            emptyText.setText(R.string.exercise_empty);
        }
    }

    private void returnSelection(Exercise exercise) {
        Intent data = new Intent();
        data.putExtra(EXTRA_EXERCISE_ID, exercise.getId());
        data.putExtra(EXTRA_EXERCISE_NAME, exercise.getName());
        setResult(RESULT_OK, data);
        finish();
    }
}
