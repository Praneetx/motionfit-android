package io.github.praneetx.motionfit.exercises;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * One exercise from the bundled library. Immutable value object; the fields are
 * trimmed copies of what the asset file contains.
 */
public final class Exercise {

    private final String id;
    private final String name;
    private final String bodyPart;
    private final String target;
    private final String equipment;
    private final List<String> secondaryMuscles;
    private final List<String> steps;

    public Exercise(String id, String name, String bodyPart, String target, String equipment,
                    List<String> secondaryMuscles, List<String> steps) {
        this.id = id;
        this.name = name;
        this.bodyPart = safe(bodyPart);
        this.target = safe(target);
        this.equipment = safe(equipment);
        this.secondaryMuscles = safeList(secondaryMuscles);
        this.steps = safeList(steps);
    }

    public String getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getBodyPart() {
        return bodyPart;
    }

    public String getTarget() {
        return target;
    }

    public String getEquipment() {
        return equipment;
    }

    public List<String> getSecondaryMuscles() {
        return secondaryMuscles;
    }

    /** Ordered, human-readable how-to steps (English). */
    public List<String> getSteps() {
        return steps;
    }

    private static String safe(String value) {
        return value == null ? "" : value;
    }

    private static List<String> safeList(List<String> values) {
        if (values == null || values.isEmpty()) {
            return Collections.emptyList();
        }
        return Collections.unmodifiableList(new ArrayList<>(values));
    }
}
