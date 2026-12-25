package io.github.praneetx.motionfit.exercises;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * In-memory exercise library loaded once from {@code assets/exercises.json}.
 *
 * <p>The bundled file (1,324 exercises) is MIT-licensed metadata from the
 * exercises-dataset project; parsing it takes long enough that callers should
 * use {@link #loadAsync} on first use instead of the synchronous
 * {@link #get} on the main thread.</p>
 */
public class ExerciseCatalog {

    private static final String TAG = "ExerciseCatalog";
    private static final String ASSET_PATH = "exercises.json";

    /** Receives the loaded catalog (or a failure) on the main thread. */
    public interface LoadCallback {
        void onLoaded(ExerciseCatalog catalog);

        void onError();
    }

    private static final ExecutorService LOADER = Executors.newSingleThreadExecutor(runnable -> {
        Thread thread = new Thread(runnable, "exercise-catalog-loader");
        thread.setDaemon(true);
        return thread;
    });

    private static volatile ExerciseCatalog instance;

    /**
     * Synchronous access. The first call parses the whole asset, so prefer
     * {@link #loadAsync} on the main thread; after the first load this is cheap.
     */
    public static ExerciseCatalog get(Context context) {
        ExerciseCatalog local = instance;
        if (local == null) {
            synchronized (ExerciseCatalog.class) {
                if (instance == null) {
                    instance = load(context.getApplicationContext());
                    local = instance;
                }
            }
        }
        return local;
    }

    /**
     * Loads (or returns the already-loaded) catalog off the main thread. Both
     * callback methods always run on the main looper.
     */
    public static void loadAsync(Context context, LoadCallback callback) {
        LOADER.execute(() -> {
            Handler main = new Handler(Looper.getMainLooper());
            try {
                final ExerciseCatalog catalog = get(context);
                main.post(() -> callback.onLoaded(catalog));
            } catch (RuntimeException e) {
                Log.e(TAG, "Failed to load the exercise catalog", e);
                main.post(callback::onError);
            }
        });
    }

    private static ExerciseCatalog load(Context context) {
        StringBuilder json = new StringBuilder();
        try (InputStream in = context.getAssets().open(ASSET_PATH);
             BufferedReader reader = new BufferedReader(
                     new InputStreamReader(in, StandardCharsets.UTF_8))) {
            char[] buffer = new char[8192];
            int read;
            while ((read = reader.read(buffer)) != -1) {
                json.append(buffer, 0, read);
            }
        } catch (Exception e) {
            throw new IllegalStateException("Could not read " + ASSET_PATH, e);
        }
        return fromJson(json.toString());
    }

    /** Parses the bundled JSON format. Visible for testing. */
    public static ExerciseCatalog fromJson(String json) {
        try {
            JSONArray array = new JSONArray(json);
            List<Exercise> exercises = new ArrayList<>(array.length());
            for (int i = 0; i < array.length(); i++) {
                JSONObject entry = array.getJSONObject(i);
                exercises.add(new Exercise(
                        entry.getString("id"),
                        entry.getString("name"),
                        entry.optString("bodyPart", ""),
                        entry.optString("target", ""),
                        entry.optString("equipment", ""),
                        readStrings(entry.optJSONArray("secondaryMuscles")),
                        readStrings(entry.optJSONArray("steps"))));
            }
            return new ExerciseCatalog(exercises);
        } catch (JSONException e) {
            throw new IllegalStateException("Malformed exercise catalog", e);
        }
    }

    private static List<String> readStrings(JSONArray array) throws JSONException {
        List<String> values = new ArrayList<>();
        if (array != null) {
            for (int i = 0; i < array.length(); i++) {
                values.add(array.getString(i));
            }
        }
        return values;
    }

    private final List<Exercise> exercises;
    private final Map<String, Exercise> byId;

    /** Visible for testing: builds a catalog from an in-memory list. */
    ExerciseCatalog(List<Exercise> exercises) {
        List<Exercise> copy = new ArrayList<>(exercises);
        this.exercises = Collections.unmodifiableList(copy);
        Map<String, Exercise> map = new HashMap<>();
        for (Exercise exercise : copy) {
            map.put(exercise.getId(), exercise);
        }
        this.byId = Collections.unmodifiableMap(map);
    }

    /** All exercises, in bundled (name-sorted) order. */
    public List<Exercise> getAll() {
        return exercises;
    }

    /** Returns the exercise with this id, or {@code null}. */
    public Exercise getById(String id) {
        return id == null ? null : byId.get(id);
    }

    /**
     * Filters the library. Any parameter may be {@code null} or blank to skip
     * that filter. Search matches the exercise name case-insensitively; body
     * part and equipment match whole values case-insensitively.
     */
    public List<Exercise> query(String search, String bodyPart, String equipment) {
        String needle = normalize(search);
        String part = normalize(bodyPart);
        String gear = normalize(equipment);
        if (needle == null && part == null && gear == null) {
            return exercises;
        }
        List<Exercise> results = new ArrayList<>();
        for (Exercise exercise : exercises) {
            if (part != null && !part.equals(normalize(exercise.getBodyPart()))) {
                continue;
            }
            if (gear != null && !gear.equals(normalize(exercise.getEquipment()))) {
                continue;
            }
            if (needle != null && !normalize(exercise.getName()).contains(needle)) {
                continue;
            }
            results.add(exercise);
        }
        return results;
    }

    /** Distinct body parts in first-seen order. */
    public List<String> bodyParts() {
        return distinctValues(Exercise::getBodyPart);
    }

    /** Distinct equipment values in first-seen order. */
    public List<String> equipmentValues() {
        return distinctValues(Exercise::getEquipment);
    }

    private List<String> distinctValues(java.util.function.Function<Exercise, String> field) {
        List<String> values = new ArrayList<>();
        for (Exercise exercise : exercises) {
            String value = field.apply(exercise);
            if (!value.isEmpty() && !values.contains(value)) {
                values.add(value);
            }
        }
        return values;
    }

    private static String normalize(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim().toLowerCase(Locale.ROOT);
        return trimmed.isEmpty() ? null : trimmed;
    }

    /** "body weight" -> "Body Weight"; blank values become "". */
    public static String pretty(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "";
        }
        String[] words = value.trim().split("\\s+");
        StringBuilder text = new StringBuilder();
        for (String word : words) {
            if (text.length() > 0) {
                text.append(' ');
            }
            text.append(Character.toUpperCase(word.charAt(0)))
                    .append(word.substring(1));
        }
        return text.toString();
    }
}
