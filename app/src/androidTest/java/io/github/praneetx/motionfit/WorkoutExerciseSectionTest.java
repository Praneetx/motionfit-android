package io.github.praneetx.motionfit;

import static androidx.test.espresso.Espresso.onData;
import static androidx.test.espresso.Espresso.onView;
import static androidx.test.espresso.action.ViewActions.click;
import static androidx.test.espresso.assertion.ViewAssertions.matches;
import static androidx.test.espresso.matcher.RootMatchers.isPlatformPopup;
import static androidx.test.espresso.matcher.ViewMatchers.isDisplayed;
import static androidx.test.espresso.matcher.ViewMatchers.withEffectiveVisibility;
import static androidx.test.espresso.matcher.ViewMatchers.withId;
import static org.hamcrest.CoreMatchers.allOf;
import static org.hamcrest.CoreMatchers.instanceOf;
import static org.hamcrest.CoreMatchers.is;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;

import android.view.View;

import androidx.test.core.app.ActivityScenario;
import androidx.test.espresso.matcher.ViewMatchers;
import androidx.test.ext.junit.runners.AndroidJUnit4;
import androidx.test.platform.app.InstrumentationRegistry;

import io.github.praneetx.motionfit.activities.WorkoutEditActivity;
import io.github.praneetx.motionfit.exercises.ExerciseCatalog;
import io.github.praneetx.motionfit.exercises.Exercise;

import org.junit.Test;
import org.junit.runner.RunWith;

/**
 * The exercise field in the workout editor is Strength Training only: hidden
 * for every other type, shown for strength, hidden again on change.
 */
@RunWith(AndroidJUnit4.class)
public class WorkoutExerciseSectionTest {

    private static void selectType(String label) {
        onView(withId(R.id.workoutTypeSpinner)).perform(click());
        onData(allOf(is(instanceOf(String.class)), is(label)))
                .inRoot(isPlatformPopup())
                .perform(click());
    }

    private static View exerciseSection(ActivityScenario<WorkoutEditActivity> scenario) {
        final View[] holder = new View[1];
        scenario.onActivity(activity ->
                holder[0] = activity.findViewById(R.id.exerciseSection));
        return holder[0];
    }

    @Test
    public void exerciseFieldHiddenForNonStrengthTypes() {
        try (ActivityScenario<WorkoutEditActivity> scenario =
                     ActivityScenario.launch(WorkoutEditActivity.class)) {
            // Default selection is "Walking": the field must be hidden.
            assertEquals(View.GONE, exerciseSection(scenario).getVisibility());

            selectType("Yoga");
            onView(withId(R.id.exerciseSection)).check(matches(
                    withEffectiveVisibility(ViewMatchers.Visibility.GONE)));

            selectType("Strength Training");
            onView(withId(R.id.exerciseSection)).check(matches(isDisplayed()));

            // Switching away must hide it again.
            selectType("Cycling");
            onView(withId(R.id.exerciseSection)).check(matches(
                    withEffectiveVisibility(ViewMatchers.Visibility.GONE)));
        }
    }

    @Test
    public void bundledExerciseResolvesForEditor() {
        // The editor resolves exercise names from the same catalog the picker uses.
        Exercise exercise = ExerciseCatalog.get(
                InstrumentationRegistry.getInstrumentation().getTargetContext())
                .getById("0025");
        assertNotNull(exercise);
        assertEquals("barbell bench press", exercise.getName());
    }
}
