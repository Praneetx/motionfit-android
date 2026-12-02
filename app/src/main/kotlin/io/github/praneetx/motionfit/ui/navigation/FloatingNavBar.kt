package io.github.praneetx.motionfit.ui.navigation

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WisePillShape
import io.github.praneetx.motionfit.ui.theme.WiseType

/**
 * The floating Wise pill navigation: an ink pill holding five destinations with
 * a lime highlight that slides to the active one. The Activity positions it
 * above the system navigation inset.
 */
@Composable
fun FloatingNavBar(
    selected: TopDestination,
    onSelect: (TopDestination) -> Unit,
    modifier: Modifier = Modifier,
) {
    BoxWithConstraints(
        modifier = modifier
            .fillMaxWidth()
            .height(WiseDimens.NavHeight)
            .clip(RoundedCornerShape(32.dp))
            .background(WiseColors.Ink)
            .padding(WiseDimens.SpaceXs),
    ) {
        val destinations = TopDestination.entries
        val itemWidth = maxWidth / destinations.size
        val highlightOffset by animateDpAsState(
            targetValue = itemWidth * selected.ordinal,
            animationSpec = tween(durationMillis = 220, easing = FastOutSlowInEasing),
            label = "nav-highlight",
        )

        Box(
            Modifier
                .offset { IntOffset(highlightOffset.roundToPx(), 0) }
                .width(itemWidth)
                .fillMaxHeight()
                .clip(WisePillShape)
                .background(WiseColors.Primary),
        )
        Row(Modifier.fillMaxSize()) {
            destinations.forEach { destination ->
                NavItem(
                    destination = destination,
                    selected = destination == selected,
                    onClick = { onSelect(destination) },
                )
            }
        }
    }
}

@Composable
private fun RowScope.NavItem(
    destination: TopDestination,
    selected: Boolean,
    onClick: () -> Unit,
) {
    val contentColor = if (selected) WiseColors.Ink else WiseColors.NavInactive
    Column(
        modifier = Modifier
            .weight(1f)
            .fillMaxHeight()
            .selectable(selected = selected, role = Role.Tab, onClick = onClick)
            .testTag(destination.testTag)
            .padding(horizontal = WiseDimens.SpaceXs),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Image(
            painter = painterResource(destination.iconRes),
            contentDescription = null,
            modifier = Modifier.size(WiseDimens.NavIcon),
            colorFilter = ColorFilter.tint(contentColor),
        )
        Spacer(Modifier.height(WiseDimens.SpaceXxs))
        Text(
            text = stringResource(destination.labelRes),
            style = WiseType.NavLabel.copy(color = contentColor),
            autoSize = TextAutoSize.StepBased(
                minFontSize = 9.sp,
                maxFontSize = 12.sp,
                stepSize = 1.sp,
            ),
            maxLines = 1,
            softWrap = false,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
        )
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun FloatingNavBarPreview() {
    MotionfitTheme {
        Box(Modifier.padding(WiseDimens.ScreenMargin)) {
            FloatingNavBar(selected = TopDestination.TODAY, onSelect = {})
        }
    }
}
