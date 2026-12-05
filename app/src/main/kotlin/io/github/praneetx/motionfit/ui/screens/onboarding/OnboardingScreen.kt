package io.github.praneetx.motionfit.ui.screens.onboarding

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WisePrimaryButton
import io.github.praneetx.motionfit.ui.components.WiseSwitchRow
import io.github.praneetx.motionfit.ui.components.wiseFieldColors
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.ValidationUtils
import io.github.praneetx.motionfit.viewmodels.OnboardingViewModel

/**
 * Short, skippable first-run setup. Skipping records only that onboarding was
 * shown; finishing saves the values on screen and asks for the optional
 * permissions only when automatic counting was chosen.
 */
@Composable
fun OnboardingRouteScreen(
    onDone: () -> Unit,
    viewModel: OnboardingViewModel = hiltViewModel(),
) {
    val context = LocalContext.current
    val state by viewModel.state.collectAsStateWithLifecycle()
    var populated by rememberSaveable { mutableStateOf(false) }
    var stepText by rememberSaveable { mutableStateOf("") }
    var minutesText by rememberSaveable { mutableStateOf("") }
    var autoEnabled by rememberSaveable { mutableStateOf(false) }
    var stepError by rememberSaveable { mutableStateOf(false) }
    var minutesError by rememberSaveable { mutableStateOf(false) }
    var pendingAutoEnabled by rememberSaveable { mutableStateOf(false) }
    val invalidMessage = stringResource(R.string.goals_invalid)

    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions(),
    ) {
        // A denial is supported: manual entry still works.
        ActivityTrackingService.refresh(context)
        onDone()
    }

    fun requestMissingTrackingPermissions() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            onDone()
            return
        }
        val missing = ArrayList<String>()
        if (ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.ACTIVITY_RECOGNITION,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.ACTIVITY_RECOGNITION)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        if (missing.isEmpty()) {
            onDone()
        } else {
            permissionLauncher.launch(missing.toTypedArray())
        }
    }

    LaunchedEffect(viewModel) {
        viewModel.load()
        viewModel.events.collect { event ->
            if (event.stage == OnboardingViewModel.Stage.GOAL && !event.result.isSuccess()) {
                Toast.makeText(context, R.string.goals_save_failed, Toast.LENGTH_LONG).show()
                return@collect
            }
            if (event.stage == OnboardingViewModel.Stage.AUTO && !event.result.isSuccess()) {
                Toast.makeText(context, R.string.settings_auto_save_failed, Toast.LENGTH_LONG)
                    .show()
                return@collect
            }
            if (pendingAutoEnabled) {
                ActivityTrackingService.refresh(context)
                requestMissingTrackingPermissions()
            } else {
                onDone()
            }
        }
    }

    LaunchedEffect(state.goal) {
        val goal = state.goal
        if (!populated && goal != null) {
            populated = true
            stepText = goal.dailyStepGoal.toString()
            minutesText = goal.dailyWorkoutMinutesGoal.toString()
            autoEnabled = state.autoStepsEnabled
        }
    }

    OnboardingContent(
        stepText = stepText,
        onStepChange = { value ->
            if (value.length <= 7) {
                stepText = value
                stepError = false
            }
        },
        stepError = stepError,
        minutesText = minutesText,
        onMinutesChange = { value ->
            if (value.length <= 4) {
                minutesText = value
                minutesError = false
            }
        },
        minutesError = minutesError,
        invalidMessage = invalidMessage,
        autoEnabled = autoEnabled,
        onAutoChange = { autoEnabled = it },
        onFinish = {
            val steps = ValidationUtils.parsePositive(stepText, ValidationUtils.MAX_STEP_GOAL)
            stepError = !steps.isValid()
            val minutes = ValidationUtils.parsePositive(
                minutesText,
                ValidationUtils.MAX_MINUTES_GOAL,
            )
            minutesError = !minutes.isValid()
            if (steps.isValid() && minutes.isValid()) {
                pendingAutoEnabled = autoEnabled
                viewModel.finish(steps.value, minutes.value, autoEnabled)
            }
        },
        onSkip = {
            pendingAutoEnabled = false
            viewModel.skip()
        },
    )
}

@Composable
private fun OnboardingContent(
    stepText: String,
    onStepChange: (String) -> Unit,
    stepError: Boolean,
    minutesText: String,
    onMinutesChange: (String) -> Unit,
    minutesError: Boolean,
    invalidMessage: String,
    autoEnabled: Boolean,
    onAutoChange: (Boolean) -> Unit,
    onFinish: () -> Unit,
    onSkip: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f)
                .statusBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                    bottom = WiseDimens.SpaceLg,
                ),
        ) {
            Text(
                text = stringResource(R.string.onboarding_welcome_title),
                style = WiseType.ScreenTitle,
                modifier = Modifier
                    .semantics { heading() }
                    .testTag("onboarding_title"),
            )
            Text(
                text = stringResource(R.string.onboarding_welcome_body),
                style = WiseType.Secondary,
                modifier = Modifier.padding(top = WiseDimens.SpaceSm),
            )

            WiseCard(
                containerColor = WiseColors.Ink,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceXl),
            ) {
                Text(
                    text = stringResource(R.string.onboarding_privacy_title),
                    style = WiseType.SectionTitle.copy(color = WiseColors.Primary),
                )
                Text(
                    text = stringResource(R.string.onboarding_privacy_body),
                    style = WiseType.Caption.copy(color = WiseColors.Canvas),
                    modifier = Modifier
                        .padding(top = WiseDimens.SpaceSm)
                        .testTag("onboarding_privacy"),
                )
            }

            WiseCard(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg),
            ) {
                Text(
                    text = stringResource(R.string.onboarding_goals_title),
                    style = WiseType.SectionTitle,
                )
                Text(
                    text = stringResource(R.string.onboarding_goals_body),
                    style = WiseType.Secondary,
                    modifier = Modifier.padding(top = WiseDimens.SpaceXs),
                )
                OutlinedTextField(
                    value = stepText,
                    onValueChange = onStepChange,
                    label = { Text(stringResource(R.string.goals_step_label)) },
                    singleLine = true,
                    isError = stepError,
                    supportingText = if (stepError) {
                        { Text(invalidMessage) }
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    textStyle = WiseType.Body,
                    shape = RoundedCornerShape(WiseDimens.RadiusMd),
                    colors = wiseFieldColors(),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = WiseDimens.SpaceLg)
                        .testTag("onboarding_step_input"),
                )
                OutlinedTextField(
                    value = minutesText,
                    onValueChange = onMinutesChange,
                    label = { Text(stringResource(R.string.goals_minutes_label)) },
                    singleLine = true,
                    isError = minutesError,
                    supportingText = if (minutesError) {
                        { Text(invalidMessage) }
                    } else {
                        null
                    },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    textStyle = WiseType.Body,
                    shape = RoundedCornerShape(WiseDimens.RadiusMd),
                    colors = wiseFieldColors(),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = WiseDimens.SpaceMd)
                        .testTag("onboarding_minutes_input"),
                )
            }

            WiseCard(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg),
            ) {
                WiseSwitchRow(
                    label = stringResource(R.string.onboarding_auto_title),
                    checked = autoEnabled,
                    onToggle = onAutoChange,
                    toggleTag = "onboarding_auto_toggle",
                    switchTag = "onboarding_auto_switch",
                )
                Text(
                    text = stringResource(R.string.onboarding_auto_body),
                    style = WiseType.Secondary,
                    modifier = Modifier.padding(top = WiseDimens.SpaceSm),
                )
                Text(
                    text = stringResource(R.string.onboarding_auto_permission_note),
                    style = WiseType.Caption,
                    modifier = Modifier.padding(top = WiseDimens.SpaceMd),
                )
            }
        }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .imePadding()
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceMd,
                    bottom = WiseDimens.SpaceLg,
                ),
        ) {
            WisePrimaryButton(
                text = stringResource(R.string.onboarding_finish),
                onClick = onFinish,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("onboarding_finish"),
            )
            TextButton(
                onClick = onSkip,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("onboarding_skip"),
                colors = ButtonDefaults.textButtonColors(contentColor = WiseColors.Ink),
            ) {
                Text(
                    text = stringResource(R.string.onboarding_skip),
                    style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
                )
            }
        }
    }
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun OnboardingPreview() {
    MotionfitTheme {
        OnboardingContent(
            stepText = "8000",
            onStepChange = {},
            stepError = false,
            minutesText = "30",
            onMinutesChange = {},
            minutesError = false,
            invalidMessage = "Goals must be whole numbers greater than zero.",
            autoEnabled = true,
            onAutoChange = {},
            onFinish = {},
            onSkip = {},
        )
    }
}
