package io.github.praneetx.motionfit.macrobenchmark

import androidx.benchmark.macro.StartupMode
import androidx.benchmark.macro.StartupTimingMetric
import androidx.benchmark.macro.junit4.MacrobenchmarkRule
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.uiautomator.By
import androidx.test.uiautomator.Until
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Cold-start measurements against the minified benchmark build. Requires a
 * device or an API 28+ emulator: `:benchmark:connectedBenchmarkAndroidTest`.
 *
 * Only startup is measured here. Scroll jank needs seeded workout data first,
 * which the app cannot create through its public UI from an instrumentation
 * process; that stays on the manual list.
 */
@RunWith(AndroidJUnit4::class)
class StartupBenchmark {

    @get:Rule
    val benchmarkRule = MacrobenchmarkRule()

    @Test
    fun coldStartupToFirstFrame() = benchmarkRule.measureRepeated(
        packageName = "io.github.praneetx.motionfit",
        metrics = listOf(StartupTimingMetric()),
        iterations = 5,
        startupMode = StartupMode.COLD,
        setupBlock = {
            // A fresh install lands on onboarding; finish it once so later
            // iterations measure the steady-state Today screen.
            startActivityAndWait()
            val skip = device.wait(Until.findObject(By.text("Skip for now")), 3_000)
            skip?.click()
            device.waitForIdle()
            pressHome()
        },
    ) {
        startActivityAndWait()
        device.waitForIdle()
    }
}
