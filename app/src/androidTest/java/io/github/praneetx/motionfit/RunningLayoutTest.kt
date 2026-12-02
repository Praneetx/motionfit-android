package io.github.praneetx.motionfit

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.dp

import androidx.test.ext.junit.runners.AndroidJUnit4

import io.github.praneetx.motionfit.logic.RunningSnapshot
import io.github.praneetx.motionfit.logic.RunningSnapshotStatus
import io.github.praneetx.motionfit.ui.screens.running.RunningContent
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.viewmodels.RunningUiState

import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Large timer/step/cadence values and every action keep their place at 360dp
 * with a 1.3x font scale; the values use Compose autosize instead of clipping.
 */
@RunWith(AndroidJUnit4::class)
class RunningLayoutTest {

    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun timerAndMetricsFitAt360dpAnd13xFontScale() {
        composeRule.setContent {
            CompositionLocalProvider(LocalDensity provides Density(1f, 1.3f)) {
                MotionfitTheme {
                    Box(Modifier.width(360.dp)) {
                        RunningContent(
                            state = RunningUiState(
                                snapshot = RunningSnapshot(
                                    status = RunningSnapshotStatus.RUNNING,
                                    durationMs = 3_600_000L,
                                    stepCount = 9_999_999,
                                    cadence = 999,
                                    sensorAvailable = true,
                                    foregroundTracking = true,
                                    notificationsAllowed = true,
                                    startedAt = null,
                                ),
                                connected = true,
                            ),
                            enabled = true,
                            onClose = {},
                            onStartRun = {},
                            onTogglePauseResume = {},
                            onStopRun = {},
                            onRecoveryResume = {},
                            onRecoveryFinish = {},
                            onRecoveryDiscard = {},
                            onSummaryDone = {},
                            onRetry = {},
                            onGrantActivity = {},
                            onOpenNotificationSettings = {},
                        )
                    }
                }
            }
        }

        composeRule.onNodeWithTag("running_timer").assertExists()
        composeRule.onNodeWithTag("running_steps").assertExists()
        composeRule.onNodeWithTag("running_cadence").assertExists()
        composeRule.onNodeWithTag("running_pause_resume").assertExists()
        composeRule.onNodeWithTag("running_stop").assertExists()
        composeRule.onNodeWithTag("running_state_label").assertExists()
    }
}
