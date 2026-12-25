package io.github.praneetx.motionfit.exercises;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/**
 * Plain-JVM tests for catalog querying and display helpers. The JSON parse
 * itself is covered by the instrumented {@code ExerciseCatalogAssetTest}.
 */
public class ExerciseCatalogTest {

    private static Exercise exercise(String id, String name, String bodyPart,
                                     String equipment) {
        return new Exercise(id, name, bodyPart, "target", equipment,
                Collections.singletonList("helper"), Arrays.asList("step one", "step two"));
    }

    private static ExerciseCatalog catalog() {
        List<Exercise> exercises = new ArrayList<>();
        exercises.add(exercise("0001", "3/4 sit-up", "waist", "body weight"));
        exercises.add(exercise("0025", "barbell bench press", "chest", "barbell"));
        exercises.add(exercise("0034", "biceps curl", "upper arms", "dumbbell"));
        exercises.add(exercise("0065", "kettlebell swing", "upper legs", "kettlebell"));
        return new ExerciseCatalog(exercises);
    }

    @Test
    public void queryWithoutFiltersReturnsEverything() {
        assertEquals(4, catalog().query(null, null, null).size());
        assertEquals(4, catalog().query("", "  ", "").size());
    }

    @Test
    public void searchMatchesNamesCaseInsensitively() {
        List<Exercise> results = catalog().query("BENCH", null, null);
        assertEquals(1, results.size());
        assertEquals("0025", results.get(0).getId());
    }

    @Test
    public void bodyPartFilterIsCaseInsensitive() {
        List<Exercise> results = catalog().query(null, "UPPER ARMS", null);
        assertEquals(1, results.size());
        assertEquals("0034", results.get(0).getId());
    }

    @Test
    public void equipmentFilterIsCaseInsensitive() {
        List<Exercise> results = catalog().query(null, null, "Body Weight");
        assertEquals(1, results.size());
        assertEquals("0001", results.get(0).getId());
    }

    @Test
    public void filtersCombine() {
        List<Exercise> results = catalog().query("curl", "upper arms", "dumbbell");
        assertEquals(1, results.size());
        assertEquals("0034", results.get(0).getId());

        assertTrue("body part mismatch must exclude the row",
                catalog().query("curl", "chest", "dumbbell").isEmpty());
        assertTrue("equipment mismatch must exclude the row",
                catalog().query("curl", "upper arms", "barbell").isEmpty());
    }

    @Test
    public void getByIdKnownAndUnknown() {
        assertNotNull(catalog().getById("0065"));
        assertNull(catalog().getById("9999"));
        assertNull(catalog().getById(null));
    }

    @Test
    public void bodyPartsAndEquipmentAreDistinct() {
        ExerciseCatalog catalog = catalog();
        assertEquals(Arrays.asList("waist", "chest", "upper arms", "upper legs"),
                catalog.bodyParts());
        assertEquals(4, catalog.equipmentValues().size());
    }

    @Test
    public void prettyCapitalizesEachWord() {
        assertEquals("Body Weight", ExerciseCatalog.pretty("body weight"));
        assertEquals("Ez Barbell", ExerciseCatalog.pretty("ez barbell"));
        assertEquals("", ExerciseCatalog.pretty(""));
        assertEquals("", ExerciseCatalog.pretty("   "));
        assertEquals("", ExerciseCatalog.pretty(null));
    }

    @Test
    public void exerciseExposesStepsAndMuscles() {
        Exercise exercise = catalog().getById("0001");
        assertNotNull(exercise);
        assertEquals(Arrays.asList("step one", "step two"), exercise.getSteps());
        assertEquals(Collections.singletonList("helper"), exercise.getSecondaryMuscles());
        assertFalse(exercise.getSteps().isEmpty());
    }
}
