package io.github.praneetx.motionfit.models

/**
 * A single consolidated step total for one calendar date.
 */
class DailySteps @JvmOverloads constructor(
    var activityDate: String? = null,
    var steps: Int = 0,
    var source: String? = null,
) {

    var id: Long = 0

    /**
     * Latest raw `TYPE_STEP_COUNTER` reading applied to this date, or `null`
     * when no automatic reading has been applied.
     */
    var lastRawSensor: Long? = null

    var createdAt: String? = null

    var updatedAt: String? = null

    companion object {
        /** Value used when the user typed the number manually. */
        const val SOURCE_MANUAL = "manual"

        /** Value used when the number came from the device step sensor. */
        const val SOURCE_SENSOR = "sensor"

        /** Value used when a manual correction becomes the new sensor checkpoint. */
        const val SOURCE_SENSOR_ADJUSTED = "sensor_adjusted"
    }
}
