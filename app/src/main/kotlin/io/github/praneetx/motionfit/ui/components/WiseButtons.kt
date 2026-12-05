package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType

/**
 * The three Wise button treatments: lime primary, quiet secondary and the
 * outlined destructive action. Every button keeps a 48dp touch target.
 */
@Composable
fun WisePrimaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.Primary,
            contentColor = WiseColors.Ink,
            disabledContainerColor = WiseColors.Primary.copy(alpha = 0.4f),
            disabledContentColor = WiseColors.Ink.copy(alpha = 0.5f),
        ),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        WiseButtonLabel(text)
    }
}

@Composable
fun WiseSecondaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.CanvasSoft,
            contentColor = WiseColors.Ink,
        ),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        WiseButtonLabel(text)
    }
}

/** White button with an ink hairline border, used for secondary form actions. */
@Composable
fun WiseTertiaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.Canvas,
            contentColor = WiseColors.Ink,
            disabledContainerColor = WiseColors.Canvas,
            disabledContentColor = WiseColors.Ink.copy(alpha = 0.5f),
        ),
        border = BorderStroke(WiseDimens.Hairline, WiseColors.Ink),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        WiseButtonLabel(text)
    }
}

@Composable
fun WiseDestructiveButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.Canvas,
            contentColor = WiseColors.Negative,
            disabledContainerColor = WiseColors.Canvas,
            disabledContentColor = WiseColors.Negative.copy(alpha = 0.5f),
        ),
        border = BorderStroke(WiseDimens.Hairline, WiseColors.Negative),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        WiseButtonLabel(text, color = WiseColors.Negative)
    }
}

@Composable
private fun WiseButtonLabel(text: String, color: Color = WiseColors.Ink) {
    Text(
        text = text,
        style = WiseType.Button.copy(color = color),
        maxLines = 1,
        overflow = TextOverflow.Ellipsis,
        textAlign = TextAlign.Center,
    )
}
