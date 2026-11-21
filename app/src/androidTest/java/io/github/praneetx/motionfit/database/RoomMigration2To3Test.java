package io.github.praneetx.motionfit.database;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;

import androidx.sqlite.db.SupportSQLiteDatabase;
import androidx.test.ext.junit.runners.AndroidJUnit4;
import androidx.test.platform.app.InstrumentationRegistry;

import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;

/**
 * Proves the hand-written version-2 schema upgrades to the Room-owned version 3.
 *
 * <p>The version-2 fixture is built by the production
 * {@link FitnessDatabaseHelper} at an explicit target version, so it is the
 * real historical DDL (CHECK constraints included). Opening it through
 * {@link MotionfitDatabase#openForTest(Context, String)} exercises the real
 * migration and Room's own schema validation.</p>
 */
@RunWith(AndroidJUnit4.class)
public class RoomMigration2To3Test {

    private static final String UPGRADE_DB = "room_v3_upgrade_test.db";
    private static final String FRESH_DB = "room_v3_fresh_test.db";

    private static final String DATE = "2032-06-07";
    private static final String OTHER_DATE = "2032-06-08";
    private static final String STAMP = "2032-06-07T07:00:00";

    private Context context;

    @Before
    public void setUp() {
        context = InstrumentationRegistry.getInstrumentation().getTargetContext();
        context.deleteDatabase(UPGRADE_DB);
        context.deleteDatabase(FRESH_DB);
    }

    @After
    public void tearDown() {
        context.deleteDatabase(UPGRADE_DB);
        context.deleteDatabase(FRESH_DB);
    }

    @Test
    public void versionTwoDatabase_upgradesToV3AndPreservesEverything() {
        createVersionTwoDatabase();

        MotionfitDatabase room = MotionfitDatabase.openForTest(context, UPGRADE_DB);
        try {
            SupportSQLiteDatabase db = room.getOpenHelper().getWritableDatabase();

            assertEquals("migration must set user_version to 3", 3, db.getVersion());

            try (Cursor cursor = db.query(
                    "SELECT steps, source, last_raw_sensor, created_at, updated_at" +
                            " FROM daily_steps WHERE activity_date = ?",
                    new String[]{DATE})) {
                assertTrue("daily_steps row must survive", cursor.moveToFirst());
                assertEquals(5123, cursor.getInt(0));
                assertEquals("sensor", cursor.getString(1));
                assertEquals(987654L, cursor.getLong(2));
                assertEquals(STAMP, cursor.getString(3));
                assertEquals(STAMP, cursor.getString(4));
                assertFalse(cursor.moveToNext());
            }

            try (Cursor cursor = db.query(
                    "SELECT workout_type, duration_minutes, duration_seconds, step_count, notes" +
                            " FROM workouts ORDER BY id")) {
                assertTrue(cursor.moveToFirst());
                assertEquals("Running", cursor.getString(0));
                assertEquals(31, cursor.getInt(1));
                assertEquals(1860, cursor.getInt(2));
                assertEquals(4200, cursor.getInt(3));
                assertEquals("morning loop", cursor.getString(4));

                assertTrue(cursor.moveToNext());
                assertEquals("Yoga", cursor.getString(0));
                assertEquals(20, cursor.getInt(1));
                assertTrue("nullable duration_seconds must stay NULL", cursor.isNull(2));
                assertTrue("nullable step_count must stay NULL", cursor.isNull(3));
                assertTrue("nullable notes must stay NULL", cursor.isNull(4));
                assertFalse(cursor.moveToNext());
            }

            try (Cursor cursor = db.query(
                    "SELECT daily_step_goal, daily_workout_minutes_goal, updated_at" +
                            " FROM fitness_goals WHERE id = 1")) {
                assertTrue("goal row must survive", cursor.moveToFirst());
                assertEquals(12345, cursor.getInt(0));
                assertEquals(45, cursor.getInt(1));
                assertEquals(STAMP, cursor.getString(2));
            }

            try (Cursor cursor = db.query(
                    "SELECT setting_value FROM app_settings WHERE setting_key = ?",
                    new String[]{"custom_legacy_key"})) {
                assertTrue("unknown setting rows must survive", cursor.moveToFirst());
                assertEquals("kept", cursor.getString(0));
            }

            try (Cursor cursor = db.query(
                    "SELECT status, started_at, started_elapsed_ms, accumulated_ms, duration_ms," +
                            " last_resumed_elapsed_ms, step_count, start_raw_steps, last_raw_steps," +
                            " boot_count, interrupted FROM running_sessions WHERE id = 1")) {
                assertTrue("running session must survive", cursor.moveToFirst());
                assertEquals("paused", cursor.getString(0));
                assertEquals(STAMP, cursor.getString(1));
                assertEquals(1000L, cursor.getLong(2));
                assertEquals(2500L, cursor.getLong(3));
                assertEquals(2500L, cursor.getLong(4));
                assertEquals(3500L, cursor.getLong(5));
                assertEquals(321, cursor.getInt(6));
                assertEquals(10L, cursor.getLong(7));
                assertEquals(20L, cursor.getLong(8));
                assertEquals(7L, cursor.getLong(9));
                assertEquals(0, cursor.getInt(10));
            }

            assertTrue("activity_date must stay unique", indexExists(db, "daily_steps",
                    "index_daily_steps_activity_date", true));
            assertTrue("workout_date index must be recreated", indexExists(db, "workouts",
                    "index_workouts_workout_date", false));
            assertTrue("workout_type index must be recreated", indexExists(db, "workouts",
                    "index_workouts_workout_type", false));
        } finally {
            room.close();
        }

        // Reopening must not re-run the migration or lose rows.
        MotionfitDatabase reopened = MotionfitDatabase.openForTest(context, UPGRADE_DB);
        try {
            SupportSQLiteDatabase db = reopened.getOpenHelper().getWritableDatabase();
            assertEquals(3, db.getVersion());
            try (Cursor cursor = db.query("SELECT COUNT(*) FROM daily_steps")) {
                cursor.moveToFirst();
                assertEquals(1L, cursor.getLong(0));
            }
        } finally {
            reopened.close();
        }
    }

    @Test
    public void freshDatabase_createsV3AndSeedsDefaults() {
        MotionfitDatabase room = MotionfitDatabase.openForTest(context, FRESH_DB);
        try {
            SupportSQLiteDatabase db = room.getOpenHelper().getWritableDatabase();
            assertEquals(3, db.getVersion());

            try (Cursor cursor = db.query(
                    "SELECT daily_step_goal, daily_workout_minutes_goal FROM fitness_goals WHERE id = 1")) {
                assertTrue("fresh install must seed the goal row", cursor.moveToFirst());
                assertEquals(DatabaseContract.DEFAULT_STEP_GOAL, cursor.getInt(0));
                assertEquals(DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL, cursor.getInt(1));
            }

            try (Cursor cursor = db.query("SELECT COUNT(*) FROM app_settings")) {
                cursor.moveToFirst();
                assertEquals("fresh install must seed the five default settings", 5L, cursor.getLong(0));
            }

            try (Cursor cursor = db.query(
                    "SELECT setting_value FROM app_settings WHERE setting_key = ?",
                    new String[]{DatabaseContract.SETTING_AUTO_STEPS_ENABLED})) {
                assertTrue(cursor.moveToFirst());
                assertEquals(String.valueOf(DatabaseContract.DEFAULT_AUTO_STEPS_ENABLED),
                        cursor.getString(0));
            }

            try (Cursor cursor = db.query(
                    "SELECT setting_value FROM app_settings WHERE setting_key = ?",
                    new String[]{DatabaseContract.SETTING_REMINDER_HOUR})) {
                assertTrue(cursor.moveToFirst());
                assertEquals(String.valueOf(DatabaseContract.DEFAULT_REMINDER_HOUR),
                        cursor.getString(0));
            }

            try (Cursor cursor = db.query("SELECT COUNT(*) FROM running_sessions")) {
                cursor.moveToFirst();
                assertEquals("fresh install must not invent a run", 0L, cursor.getLong(0));
            }
        } finally {
            room.close();
        }
    }

    private void createVersionTwoDatabase() {
        FitnessDatabaseHelper helper = new FitnessDatabaseHelper(context, UPGRADE_DB, 2);
        SQLiteDatabase db = helper.getWritableDatabase();
        try {
            ContentValues steps = new ContentValues();
            steps.put("activity_date", DATE);
            steps.put("steps", 5123);
            steps.put("source", "sensor");
            steps.put("last_raw_sensor", 987654L);
            steps.put("created_at", STAMP);
            steps.put("updated_at", STAMP);
            assertTrue(db.insertOrThrow("daily_steps", null, steps) > 0);

            ContentValues running = new ContentValues();
            running.put("workout_type", "Running");
            running.put("workout_date", DATE);
            running.put("duration_minutes", 31);
            running.put("duration_seconds", 1860);
            running.put("step_count", 4200);
            running.put("notes", "morning loop");
            running.put("created_at", STAMP);
            running.put("updated_at", STAMP);
            assertTrue(db.insertOrThrow("workouts", null, running) > 0);

            ContentValues yoga = new ContentValues();
            yoga.put("workout_type", "Yoga");
            yoga.put("workout_date", OTHER_DATE);
            yoga.put("duration_minutes", 20);
            yoga.put("created_at", STAMP);
            yoga.put("updated_at", STAMP);
            assertTrue(db.insertOrThrow("workouts", null, yoga) > 0);

            ContentValues goal = new ContentValues();
            goal.put("daily_step_goal", 12345);
            goal.put("daily_workout_minutes_goal", 45);
            goal.put("updated_at", STAMP);
            assertEquals(1, db.update("fitness_goals", goal, "id = 1", null));

            ContentValues custom = new ContentValues();
            custom.put("setting_key", "custom_legacy_key");
            custom.put("setting_value", "kept");
            assertTrue(db.insertOrThrow("app_settings", null, custom) > 0);

            ContentValues session = new ContentValues();
            session.put("id", 1);
            session.put("status", "paused");
            session.put("started_at", STAMP);
            session.put("started_elapsed_ms", 1000L);
            session.put("accumulated_ms", 2500L);
            session.put("duration_ms", 2500L);
            session.put("last_resumed_elapsed_ms", 3500L);
            session.put("step_count", 321);
            session.put("start_raw_steps", 10L);
            session.put("last_raw_steps", 20L);
            session.put("boot_count", 7L);
            session.put("interrupted", 0);
            session.put("created_at", STAMP);
            session.put("updated_at", STAMP);
            assertTrue(db.insertOrThrow("running_sessions", null, session) > 0);
        } finally {
            db.close();
        }
    }

    private static boolean indexExists(SupportSQLiteDatabase db, String table,
                                       String indexName, boolean expectedUnique) {
        boolean found = false;
        try (Cursor cursor = db.query("PRAGMA index_list(`" + table + "`)")) {
            int nameIndex = cursor.getColumnIndexOrThrow("name");
            int uniqueIndex = cursor.getColumnIndexOrThrow("unique");
            while (cursor.moveToNext()) {
                if (indexName.equals(cursor.getString(nameIndex))) {
                    found = true;
                    assertEquals("uniqueness of " + indexName,
                            expectedUnique, cursor.getInt(uniqueIndex) != 0);
                }
            }
        }
        return found;
    }
}
