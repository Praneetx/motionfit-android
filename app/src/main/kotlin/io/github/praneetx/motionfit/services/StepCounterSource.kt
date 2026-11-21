package io.github.praneetx.motionfit.services

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.util.Log

/**
 * The single owner of the [Sensor.TYPE_STEP_COUNTER] registration.
 *
 * The source reports raw cumulative values since boot. It deliberately keeps no
 * per-session baseline: the daily checkpoint lives in the database so it
 * survives process death and every consumer sees the same epoch.
 */
class StepCounterSource(context: Context) : SensorEventListener {

    /** Callbacks are delivered on the sensor manager's main-thread looper. */
    interface Listener {
        fun onRawReading(raw: Long)

        fun onUnavailable()
    }

    private val sensorManager: SensorManager? =
        context.applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager?

    private val stepCounter: Sensor? =
        sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)

    private var listener: Listener? = null
    private var registered = false

    /** True when the device advertises a hardware step counter. */
    fun isAvailable(): Boolean = stepCounter != null

    fun isRunning(): Boolean = registered

    /**
     * Registers the only step-counter listener. Returns false when the sensor or
     * registration is unavailable; callers must not fall back to another sensor.
     */
    fun start(newListener: Listener?): Boolean {
        if (registered) {
            listener = newListener
            return true
        }
        listener = newListener
        if (sensorManager == null || stepCounter == null) {
            notifyUnavailable()
            return false
        }
        registered = sensorManager.registerListener(
            this,
            stepCounter,
            SensorManager.SENSOR_DELAY_NORMAL,
        )
        if (!registered) {
            Log.w(TAG, "Step-counter registration failed")
            notifyUnavailable()
        }
        return registered
    }

    fun stop() {
        if (sensorManager != null && registered) {
            sensorManager.unregisterListener(this)
        }
        registered = false
        listener = null
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (!registered || event == null || event.sensor == null ||
            event.sensor.type != Sensor.TYPE_STEP_COUNTER ||
            event.values.isEmpty()
        ) {
            return
        }
        val raw = Math.max(0L, Math.round(event.values[0].toDouble()))
        listener?.onRawReading(raw)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // A step counter has no useful accuracy adjustment.
    }

    private fun notifyUnavailable() {
        listener?.onUnavailable()
    }

    private companion object {
        private const val TAG = "StepCounterSource"
    }
}
