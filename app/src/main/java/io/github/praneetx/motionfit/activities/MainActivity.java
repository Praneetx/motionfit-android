package io.github.praneetx.motionfit.activities;

import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.TextView;
import android.widget.Toast;

import androidx.lifecycle.ViewModelProvider;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import dagger.hilt.android.AndroidEntryPoint;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.adapters.WorkoutAdapter;
import io.github.praneetx.motionfit.logic.GoalProgressCalculator;
import io.github.praneetx.motionfit.models.DashboardData;
import io.github.praneetx.motionfit.models.Workout;
import io.github.praneetx.motionfit.utils.DateUtils;
import io.github.praneetx.motionfit.utils.FormatUtils;
import io.github.praneetx.motionfit.utils.OperationResult;
import io.github.praneetx.motionfit.utils.UiAnimations;
import io.github.praneetx.motionfit.viewmodels.DashboardViewModel;
import io.github.praneetx.motionfit.views.FloatingNavView;
import io.github.praneetx.motionfit.views.StepsRingView;
import com.google.android.material.dialog.MaterialAlertDialogBuilder;

import java.time.LocalDate;
import java.util.List;

/**
 * Today screen (Wise restyle).
 *
 * <p>Hero dark card with the lime steps ring, a white card for workout time +
 * count, and the Recent card. Data is loaded off the main thread by
 * {@link DashboardViewModel}; presentation and navigation are unchanged.</p>
 */
@AndroidEntryPoint
public class MainActivity extends BaseActivity implements WorkoutAdapter.Listener {

    private DashboardViewModel viewModel;
    private WorkoutAdapter workoutAdapter;

    /** Selected calendar day in YYYY-MM-DD form. */
    private String selectedDate;

    /** Last step value drawn, so the count-up starts from the visible number. */
    private int lastStepsShown;

    private TextView dateView;
    private TextView stepsValue;
    private TextView stepsGoalView;
    private StepsRingView stepsProgress;
    private TextView workoutCountValue;
    private TextView workoutMinutesValue;
    private TextView workoutGoalView;
    private android.widget.ProgressBar workoutProgress;
    private TextView workoutPercentView;
    private TextView recentEmpty;
    private RecyclerView recentWorkouts;
    private View dashboardErrorState;
    private View stepsHeroCard;
    private View workoutCard;
    private View dashboardEmptyState;
    private View recentCard;
    private View editStepsButton;

    private boolean contentInstalled;
    private boolean redirectingToOnboarding;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        selectedDate = DateUtils.todayIso();
        viewModel = new ViewModelProvider(this).get(DashboardViewModel.class);
        viewModel.getStateLiveData().observe(this, this::renderState);
        viewModel.getEvent().observe(this, result -> {
            viewModel.consumeEvent();
            if (result != null && !result.isSuccess()) {
                Toast.makeText(this, result.getMessage(), Toast.LENGTH_LONG).show();
            }
        });

        // The one-time, skippable onboarding gate is read with the dashboard so
        // the database is never queried on the main thread.
        viewModel.start(selectedDate);
    }

    @Override
    protected void onResume() {
        super.onResume();
        // Re-read from SQLite every time the screen becomes visible, so returning
        // from another screen always shows fresh numbers.
        if (contentInstalled) {
            viewModel.load(selectedDate);
        }
    }

    private void renderState(DashboardViewModel.UiState state) {
        Boolean onboarded = state.getOnboardingCompleted();
        if (onboarded == null) {
            return;
        }
        if (!onboarded) {
            if (!redirectingToOnboarding) {
                redirectingToOnboarding = true;
                startActivity(new Intent(this, OnboardingActivity.class));
                finish();
            }
            return;
        }

        if (!contentInstalled) {
            setContentView(R.layout.activity_main);
            contentInstalled = true;
            bindViews();
            setUpRecycler();
            setUpActions();
        }

        if (state.getDateIso() != null) {
            selectedDate = state.getDateIso();
        }
        String displayDate = DateUtils.formatForDisplay(selectedDate);
        dateView.setText(displayDate);
        dateView.setContentDescription(getString(R.string.dashboard_date_description, displayDate));

        if (state.getLoading()) {
            return;
        }
        DashboardData data = state.getData();
        if (state.getErrorMessage() != null || data == null) {
            showLoadError();
            return;
        }
        renderDashboard(data);
    }

    private void bindViews() {
        dateView = findViewById(R.id.dashboardDate);
        stepsValue = findViewById(R.id.stepsValue);
        stepsGoalView = findViewById(R.id.stepsGoal);
        stepsProgress = findViewById(R.id.stepsProgress);
        workoutCountValue = findViewById(R.id.workoutCountValue);
        workoutMinutesValue = findViewById(R.id.workoutMinutesValue);
        workoutGoalView = findViewById(R.id.workoutGoal);
        workoutProgress = findViewById(R.id.workoutProgress);
        workoutPercentView = findViewById(R.id.workoutPercent);
        recentEmpty = findViewById(R.id.recentEmpty);
        recentWorkouts = findViewById(R.id.recentWorkouts);
        dashboardErrorState = findViewById(R.id.dashboardErrorState);
        stepsHeroCard = findViewById(R.id.stepsHeroCard);
        workoutCard = findViewById(R.id.workoutCard);
        dashboardEmptyState = findViewById(R.id.dashboardEmptyState);
        recentCard = findViewById(R.id.recentCard);
        editStepsButton = findViewById(R.id.btnEditSteps);
    }

    private void setUpRecycler() {
        workoutAdapter = new WorkoutAdapter(this);
        // The dashboard Recent list shows type / day / duration only.
        workoutAdapter.setShowActions(false);
        recentWorkouts.setLayoutManager(new LinearLayoutManager(this));
        recentWorkouts.setAdapter(workoutAdapter);
    }

    private void setUpActions() {
        // Round "+" quick-add for a new workout.
        findViewById(R.id.btnQuickAdd).setOnClickListener(v -> openWorkoutEditor(0L));

        findViewById(R.id.btnPrevDay).setOnClickListener(v -> shiftSelectedDate(-1));
        findViewById(R.id.btnNextDay).setOnClickListener(v -> shiftSelectedDate(1));

        editStepsButton.setOnClickListener(v -> openSteps());
        findViewById(R.id.btnEmptyLogSteps).setOnClickListener(v -> openSteps());
        findViewById(R.id.btnRetryDashboard).setOnClickListener(v -> viewModel.load(selectedDate));

        FloatingNavView nav = findViewById(R.id.floatingNav);
        if (nav != null) {
            nav.setActiveDestination(FloatingNavView.DEST_TODAY);
        }
    }

    private void shiftSelectedDate(int days) {
        LocalDate date = DateUtils.parseIsoDate(selectedDate).plusDays(days);
        selectedDate = date.format(DateUtils.ISO_DATE);
        viewModel.load(selectedDate);
    }

    private void renderDashboard(DashboardData data) {
        showLoadedDay();

        // Hero ring: fills once per load; the figure counts up to the total.
        stepsProgress.setProgressAnimated(
                GoalProgressCalculator.clampedPercent(data.steps, data.stepGoal));
        UiAnimations.countUp(stepsValue, lastStepsShown, data.steps);
        lastStepsShown = data.steps;
        stepsGoalView.setText(getString(R.string.of_steps_goal,
                FormatUtils.intText(data.stepGoal)));
        String stepPercent = GoalProgressCalculator.formatPercent(data.steps, data.stepGoal);
        stepsValue.setContentDescription(getString(R.string.dashboard_steps_value_description,
                FormatUtils.intText(data.steps), stepPercent, FormatUtils.intText(data.stepGoal)));
        editStepsButton.setContentDescription(
                getString(R.string.dashboard_edit_steps_on_date,
                        DateUtils.formatForDisplay(selectedDate)));

        // badge-positive: only when the daily step goal is actually reached.
        View goalBadge = findViewById(R.id.stepsGoalBadge);
        if (goalBadge != null) {
            goalBadge.setVisibility(GoalProgressCalculator.isReached(data.steps, data.stepGoal)
                    ? View.VISIBLE
                    : View.GONE);
        }

        // Workout card
        workoutCountValue.setText(FormatUtils.intText(data.workoutCount));
        workoutMinutesValue.setText(FormatUtils.intText(data.workoutMinutes));
        workoutGoalView.setText(getString(R.string.workout_time_ratio,
                FormatUtils.intText(data.workoutMinutes),
                FormatUtils.intText(data.workoutMinutesGoal)));
        workoutProgress.setProgress(
                GoalProgressCalculator.clampedPercent(data.workoutMinutes, data.workoutMinutesGoal));
        workoutPercentView.setText(
                GoalProgressCalculator.formatPercent(data.workoutMinutes, data.workoutMinutesGoal));

        // Recent workouts, or a real empty-day action instead of a zero-only page.
        List<Workout> recent = data.recentWorkouts;
        workoutAdapter.setItems(recent);
        boolean noWorkouts = recent.isEmpty();
        recentEmpty.setVisibility(noWorkouts ? View.VISIBLE : View.GONE);
        recentWorkouts.setVisibility(noWorkouts ? View.GONE : View.VISIBLE);

        boolean emptyDay = data.steps == 0 && data.workoutCount == 0 && noWorkouts;
        dashboardEmptyState.setVisibility(emptyDay ? View.VISIBLE : View.GONE);
        recentCard.setVisibility(emptyDay ? View.GONE : View.VISIBLE);
    }

    private void showLoadError() {
        dashboardErrorState.setVisibility(View.VISIBLE);
        stepsHeroCard.setVisibility(View.GONE);
        workoutCard.setVisibility(View.GONE);
        dashboardEmptyState.setVisibility(View.GONE);
        recentCard.setVisibility(View.GONE);
    }

    private void showLoadedDay() {
        dashboardErrorState.setVisibility(View.GONE);
        stepsHeroCard.setVisibility(View.VISIBLE);
        workoutCard.setVisibility(View.VISIBLE);
        // Empty/recent visibility is decided after the recent list is known.
        dashboardEmptyState.setVisibility(View.GONE);
        recentCard.setVisibility(View.VISIBLE);
    }

    private void openSteps() {
        Intent intent = new Intent(this, StepsActivity.class);
        intent.putExtra(StepsActivity.EXTRA_DATE, selectedDate);
        startActivity(intent);
        UiAnimations.fadeTransition(this);
    }

    private void openWorkoutEditor(long workoutId) {
        Intent intent = new Intent(this, WorkoutEditActivity.class);
        if (workoutId > 0L) {
            intent.putExtra(WorkoutEditActivity.EXTRA_WORKOUT_ID, workoutId);
        } else {
            intent.putExtra(WorkoutEditActivity.EXTRA_DATE, selectedDate);
        }
        startActivity(intent);
        UiAnimations.fadeTransition(this);
    }

    // ----- WorkoutAdapter.Listener -----

    @Override
    public void onWorkoutSelected(Workout workout) {
        openWorkoutEditor(workout.getId());
    }

    @Override
    public void onWorkoutEdit(Workout workout) {
        openWorkoutEditor(workout.getId());
    }

    @Override
    public void onWorkoutDelete(Workout workout) {
        new MaterialAlertDialogBuilder(this)
                .setTitle(R.string.workout_delete_title)
                .setMessage(R.string.workout_delete_message)
                .setNegativeButton(R.string.action_cancel, null)
                .setPositiveButton(R.string.action_delete,
                        (dialog, which) -> viewModel.deleteWorkout(workout.getId()))
                .show();
    }
}
