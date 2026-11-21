package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WisePillShape

/**
 * Real empty state: a short title, one sentence of guidance and, when there is
 * something the user can do, a single primary action with a 48dp target.
 */
@Composable
fun EmptyState(
    title: String,
    message: String,
    modifier: Modifier = Modifier,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(WiseDimens.CardPadding),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.headlineSmall,
            textAlign = TextAlign.Center,
        )
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            color = WiseColors.Body,
            textAlign = TextAlign.Center,
        )
        if (actionLabel != null && onAction != null) {
            Button(
                onClick = onAction,
                shape = WisePillShape,
                colors = ButtonDefaults.buttonColors(
                    containerColor = WiseColors.Primary,
                    contentColor = WiseColors.OnPrimary,
                ),
                contentPadding = PaddingValues(
                    horizontal = WiseDimens.SpaceXl,
                    vertical = WiseDimens.SpaceMd,
                ),
                modifier = Modifier.heightIn(min = WiseDimens.TouchMin),
            ) {
                Text(text = actionLabel, style = MaterialTheme.typography.labelLarge)
            }
        }
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun EmptyStatePreview() {
    MotionfitTheme {
        WiseCard(modifier = Modifier.padding(WiseDimens.ScreenMargin)) {
            EmptyState(
                title = "No workouts yet",
                message = "Add your first workout to see it here.",
                actionLabel = "Add workout",
                onAction = {},
            )
        }
    }
}
