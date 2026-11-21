package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseDimens

/**
 * Section title with an optional trailing action slot, e.g. "Step history"
 * and a "View all" text button.
 */
@Composable
fun SectionHeader(
    title: String,
    modifier: Modifier = Modifier,
    action: @Composable RowScope.() -> Unit = {},
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
    ) {
        Text(
            text = title,
            modifier = Modifier.weight(1f),
            style = MaterialTheme.typography.headlineMedium,
        )
        action()
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun SectionHeaderPreview() {
    MotionfitTheme {
        Column(Modifier.padding(WiseDimens.ScreenMargin)) {
            SectionHeader(title = "Recent workouts")
        }
    }
}
