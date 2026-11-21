package io.github.praneetx.motionfit.activities;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.widget.Toast;

import androidx.core.content.ContextCompat;
import androidx.lifecycle.ViewModelProvider;

import com.google.android.material.materialswitch.MaterialSwitch;
import com.google.android.material.textfield.TextInputEditText;

import java.util.ArrayList;

import dagger.hilt.android.AndroidEntryPoint;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.models.FitnessGoal;
import io.github.praneetx.motionfit.services.ActivityTrackingService;
import io.github.praneetx.motionfit.utils.ValidationUtils;
import io.github.praneetx.motionfit.viewmodels.OnboardingViewModel;

/**
 * Short, skippable first-run setup.
 *
 * <p>The privacy and automatic-counting explanations are visible before any
 * permission request. Skip only records that onboarding was shown: existing
 * goals, workouts and daily totals are never changed. Finish validates and saves
 * the shown goals, then asks for the two optional runtime permissions only when
 * automatic counting was chosen.</p>
 */
@AndroidEntryPoint
public class OnboardingActivity extends BaseActivity {

    private static final int REQUEST_TRACKING_PERMISSIONS = 4102;

    private OnboardingViewModel viewModel;

    private TextInputEditText stepGoalInput;
    private TextInputEditText minutesGoalInput;
    private MaterialSwitch autoSwitch;

    private boolean populated;
    private boolean waitingForPermissions;
    private boolean pendingAutoEnabled;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_onboarding);

        viewModel = new ViewModelProvider(this).get(OnboardingViewModel.class);
        viewModel.getStateLiveData().observe(this, this::renderState);
        viewModel.getEvent().observe(this, this::handleEvent);

        stepGoalInput = findViewById(R.id.onboardingStepGoalInput);
        minutesGoalInput = findViewById(R.id.onboardingMinutesGoalInput);
        autoSwitch = findViewById(R.id.onboardingAutoSwitch);

        findViewById(R.id.btnFinishOnboarding).setOnClickListener(v -> finishOnboarding());
        findViewById(R.id.btnSkipOnboarding).setOnClickListener(v -> skipOnboarding());

        viewModel.load();
    }

    private void renderState(OnboardingViewModel.UiState state) {
        if (populated || state.getLoading()) {
            return;
        }
        FitnessGoal goal = state.getGoal();
        if (goal == null) {
            return;
        }
        populated = true;
        stepGoalInput.setText(String.valueOf(goal.getDailyStepGoal()));
        minutesGoalInput.setText(String.valueOf(goal.getDailyWorkoutMinutesGoal()));
        autoSwitch.setChecked(state.getAutoStepsEnabled());
    }

    private void handleEvent(OnboardingViewModel.Event event) {
        viewModel.consumeEvent();
        if (event == null) {
            return;
        }
        if (event.getStage() == OnboardingViewModel.Stage.GOAL
                && !event.getResult().isSuccess()) {
            Toast.makeText(this, R.string.goals_save_failed, Toast.LENGTH_LONG).show();
            return;
        }
        if (event.getStage() == OnboardingViewModel.Stage.AUTO
                && !event.getResult().isSuccess()) {
            Toast.makeText(this, R.string.settings_auto_save_failed, Toast.LENGTH_LONG).show();
            return;
        }

        if (pendingAutoEnabled) {
            ActivityTrackingService.refresh(this);
            requestMissingTrackingPermissions();
        } else {
            openMain();
        }
    }

    private void finishOnboarding() {
        String rawSteps = textOf(stepGoalInput);
        ValidationUtils.ParsedInt steps =
                ValidationUtils.parsePositive(rawSteps, ValidationUtils.MAX_STEP_GOAL);
        if (!steps.isValid()) {
            stepGoalInput.setError(getString(R.string.goals_invalid));
            stepGoalInput.requestFocus();
            return;
        }

        String rawMinutes = textOf(minutesGoalInput);
        ValidationUtils.ParsedInt minutes =
                ValidationUtils.parsePositive(rawMinutes, ValidationUtils.MAX_MINUTES_GOAL);
        if (!minutes.isValid()) {
            minutesGoalInput.setError(getString(R.string.goals_invalid));
            minutesGoalInput.requestFocus();
            return;
        }

        pendingAutoEnabled = autoSwitch.isChecked();
        viewModel.finish(steps.value, minutes.value, pendingAutoEnabled);
    }

    private void skipOnboarding() {
        pendingAutoEnabled = false;
        viewModel.skip();
    }

    private void requestMissingTrackingPermissions() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            openMain();
            return;
        }

        ArrayList<String> missing = new ArrayList<>();
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACTIVITY_RECOGNITION)
                != PackageManager.PERMISSION_GRANTED) {
            missing.add(Manifest.permission.ACTIVITY_RECOGNITION);
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
                && ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS);
        }
        if (missing.isEmpty()) {
            openMain();
            return;
        }

        waitingForPermissions = true;
        requestPermissions(missing.toArray(new String[0]), REQUEST_TRACKING_PERMISSIONS);
    }

    @Override
    public void onRequestPermissionsResult(
            int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode != REQUEST_TRACKING_PERMISSIONS || !waitingForPermissions) {
            return;
        }
        waitingForPermissions = false;
        // A denial is a supported state: the app opens with manual entry and the
        // Settings/Steps status cards explain the consequence.
        ActivityTrackingService.refresh(this);
        openMain();
    }

    private void openMain() {
        Intent intent = new Intent(this, MainActivity.class);
        intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP);
        startActivity(intent);
        finish();
    }

    private static String textOf(TextInputEditText input) {
        if (input == null || input.getText() == null) {
            return "";
        }
        return input.getText().toString();
    }
}
