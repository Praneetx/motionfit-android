package io.github.praneetx.motionfit.ui.screens.workouts

import android.widget.Toast

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle

import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WiseDropdownField
import io.github.praneetx.motionfit.ui.components.WisePrimaryButton
import io.github.praneetx.motionfit.ui.components.WorkoutRow
import io.github.praneetx.motionfit.ui.navigation.FloatingNavBar
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.viewmodels.WorkoutsViewModel

/**
 * Workouts route: the full history with an optional type filter.
 *
 * The list reloads whenever the screen becomes visible again, mirroring the old
 * Activity's onResume refresh, so edits made in the editor show up immediately.
 */
@Composable
fun WorkoutsRouteScreen(
    onAddWorkout: () -> Unit,
    onOpenWorkout: (Long) -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    viewModel: WorkoutsViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current

    /** An empty filter means "all types". */
    var activeFilter by rememberSaveable { mutableStateOf("") }
    var pendingDelete by remember { mutableStateOf<Workout?>(null) }

    LaunchedEffect(Unit) {
        viewModel.load(activeFilter.ifEmpty { null })
    }

    val lifecycleOwner = LocalLifecycleOwner.current
    val skipFirstResume = remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                if (skipFirstResume.value) {
                    skipFirstResume.value = false
                } else {
                    viewModel.reload()
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    LaunchedEffect(Unit) {
        viewModel.events.collect { result ->
            if (!result.isSuccess()) {
                Toast.makeText(context, result.message, Toast.LENGTH_LONG).show()
            }
        }
    }

    WorkoutsContent(
        state = state,
        activeFilter = activeFilter,
        onFilterChange = { filter ->
            activeFilter = filter
            viewModel.load(filter.ifEmpty { null })
        },
        onRetry = { viewModel.reload() },
        onAddWorkout = onAddWorkout,
        onOpenWorkout = onOpenWorkout,
        onDeleteWorkout = { pendingDelete = it },
        onSelectTab = onSelectTab,
    )

    pendingDelete?.let { workout ->
        AlertDialog(
            onDismissRequest = { pendingDelete = null },
            title = { Text(stringResource(R.string.workout_delete_title)) },
            text = { Text(stringResource(R.string.workout_delete_message)) },
            confirmButton = {
                TextButton(
                    onClick = {
                        pendingDelete = null
                        viewModel.delete(workout.id)
                    },
                    modifier = Modifier.testTag("workouts_delete_confirm"),
                ) {
                    Text(
                        text = stringResource(R.string.action_delete),
                        color = WiseColors.NegativeDeep,
                    )
                }
            },
            dismissButton = {
                TextButton(
                    onClick = { pendingDelete = null },
                    modifier = Modifier.testTag("workouts_delete_cancel"),
                ) {
                    Text(
                        text = stringResource(R.string.action_cancel),
                        color = WiseColors.Ink,
                    )
                }
            },
            containerColor = WiseColors.Canvas,
        )
    }
}

@Composable
fun WorkoutsContent(
    state: WorkoutsViewModel.UiState,
    activeFilter: String,
    onFilterChange: (String) -> Unit,
    onRetry: () -> Unit,
    onAddWorkout: () -> Unit,
    onOpenWorkout: (Long) -> Unit,
    onDeleteWorkout: (Workout) -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    modifier: Modifier = Modifier,
) {
    val navBottomInset = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    val allTypesLabel = stringResource(R.string.workouts_filter_all)
    val filterValues = remember { listOf("") + Workout.TYPES.toList() }
    val filterLabels = filterValues.map { if (it.isEmpty()) allTypesLabel else it }
    val selectedLabel = filterLabels[
        filterValues.indexOf(activeFilter).takeIf { it >= 0 } ?: 0
    ]

    Box(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                ),
        ) {
            WorkoutsHeader(onAddWorkout)
            Spacer(Modifier.height(WiseDimens.SpaceLg))

            WiseDropdownField(
                label = stringResource(R.string.workout_type_label),
                value = selectedLabel,
                options = filterLabels,
                onSelect = { label ->
                    val index = filterLabels.indexOf(label)
                    if (index >= 0) {
                        onFilterChange(filterValues[index])
                    }
                },
                modifier = Modifier.testTag("workouts_filter"),
            )

            Spacer(Modifier.height(WiseDimens.SpaceLg))

            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
            ) {
                when {
                    state.errorMessage != null -> WorkoutsErrorCard(
                        message = state.errorMessage,
                        onRetry = onRetry,
                    )
                    state.loading && state.workouts.isEmpty() -> LoadingBox()
                    else -> WiseCard(
                        modifier = Modifier
                            .fillMaxSize()
                            .testTag("workouts_list_card"),
                    ) {
                        if (state.workouts.isEmpty()) {
                            WorkoutsEmptyState(onAddWorkout)
                        } else {
                            LazyColumn(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .weight(1f),
                                contentPadding = PaddingValues(bottom = WiseDimens.SpaceMd),
                            ) {
                                items(state.workouts, key = { it.id }) { workout ->
                                    WorkoutRow(
                                        workout = workout,
                                        onClick = { onOpenWorkout(workout.id) },
                                        onDelete = { onDeleteWorkout(workout) },
                                    )
                                    Spacer(Modifier.height(WiseDimens.SpaceSm))
                                }
                            }
                        }
                    }
                }
            }
        }

        FloatingNavBar(
            selected = TopDestination.WORKOUTS,
            onSelect = onSelectTab,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(
                    start = WiseDimens.NavMarginSide,
                    end = WiseDimens.NavMarginSide,
                    bottom = WiseDimens.NavMarginBottom,
                ),
        )
    }
}

@Composable
private fun WorkoutsHeader(onAddWorkout: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = stringResource(R.string.title_workouts),
            style = WiseType.ScreenTitle,
            modifier = Modifier
                .weight(1f)
                .testTag("workouts_title"),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        IconButton(
            onClick = onAddWorkout,
            modifier = Modifier.testTag("workouts_add"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_add),
                contentDescription = stringResource(R.string.content_desc_add),
                tint = WiseColors.Ink,
            )
        }
    }
}

@Composable
private fun WorkoutsEmptyState(onAddWorkout: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .testTag("workouts_empty"),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = stringResource(R.string.workouts_empty),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceLg),
        )
        WisePrimaryButton(
            text = stringResource(R.string.action_add_workout),
            onClick = onAddWorkout,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg, bottom = WiseDimens.SpaceLg)
                .testTag("workouts_empty_add"),
        )
    }
}

@Composable
private fun WorkoutsErrorCard(message: String, onRetry: () -> Unit) {
    WiseCard(
        modifier = Modifier
            .fillMaxWidth()
            .testTag("workouts_error_card"),
    ) {
        Text(
            text = stringResource(R.string.workouts_error_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        WisePrimaryButton(
            text = stringResource(R.string.action_retry),
            onClick = onRetry,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .testTag("workouts_retry"),
        )
    }
}

@Composable
private fun LoadingBox() {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(240.dp),
        contentAlignment = Alignment.Center,
    ) {
        CircularProgressIndicator(
            color = WiseColors.Ink,
            strokeWidth = 3.dp,
        )
    }
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun WorkoutsLoadedPreview() {
    MotionfitTheme {
        WorkoutsContent(
            state = WorkoutsViewModel.UiState(
                loading = false,
                workouts = listOf(
                    Workout("Running", "2026-11-20", 32, null).apply {
                        durationSeconds = 1945
                        stepCount = 4321
                    },
                    Workout("Yoga", "2026-11-19", 45, "Evening flow"),
                ),
            ),
            activeFilter = "",
            onFilterChange = {},
            onRetry = {},
            onAddWorkout = {},
            onOpenWorkout = {},
            onDeleteWorkout = {},
            onSelectTab = {},
        )
    }
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun WorkoutsEmptyPreview() {
    MotionfitTheme {
        WorkoutsContent(
            state = WorkoutsViewModel.UiState(loading = false),
            activeFilter = "",
            onFilterChange = {},
            onRetry = {},
            onAddWorkout = {},
            onOpenWorkout = {},
            onDeleteWorkout = {},
            onSelectTab = {},
        )
    }
}
