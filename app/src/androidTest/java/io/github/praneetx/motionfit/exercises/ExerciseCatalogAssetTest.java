package io.github.praneetx.motionfit.exercises;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertTrue;

import android.content.Context;

import androidx.test.ext.junit.runners.AndroidJUnit4;
import androidx.test.platform.app.InstrumentationRegistry;

import org.junit.Test;
import org.junit.runner.RunWith;

import java.util.List;

/**
 * Validates the real bundled asset: record count, ordering, ids and that every
 * exercise carries usable how-to steps.
 */
@RunWith(AndroidJUnit4.class)
public class ExerciseCatalogAssetTest {

    @Test
    public void bundledCatalogLoadsAndIsComplete() {
        Context context = InstrumentationRegistry.getInstrumentation().getTargetContext();
        ExerciseCatalog catalog = ExerciseCatalog.get(context);

        assertEquals(1324, catalog.getAll().size());

        // The first record of the bundled dataset.
        Exercise first = catalog.getById("0001");
        assertNotNull(first);
        assertEquals("3/4 sit-up", first.getName());
        assertEquals("waist", first.getBodyPart());
        assertEquals("body weight", first.getEquipment());
        assertFalse(first.getSteps().isEmpty());

        for (Exercise exercise : catalog.getAll()) {
            assertNotNull("every exercise needs an id", exercise.getId());
            assertFalse("every exercise needs a name", exercise.getName().trim().isEmpty());
            assertFalse("every exercise needs steps", exercise.getSteps().isEmpty());
        }

        // Sorted by name for the picker's default browsing order.
        List<Exercise> all = catalog.getAll();
        for (int i = 1; i < all.size(); i++) {
            assertTrue("catalog must stay name-sorted",
                    all.get(i - 1).getName().compareToIgnoreCase(all.get(i).getName()) <= 0);
        }

        // A representative query across name, body part and equipment.
        assertTrue(catalog.query("curl", null, null).size() > 0);
        assertEquals(29, catalog.query(null, "cardio", null).size());
        assertTrue(catalog.query(null, "chest", "barbell").size() > 0);
    }
}
