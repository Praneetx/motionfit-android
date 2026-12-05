package io.github.praneetx.motionfit.ui.components

import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.runtime.Composable
import io.github.praneetx.motionfit.ui.theme.WiseColors

/** Ink-on-canvas text field treatment shared by every Compose form. */
@Composable
fun wiseFieldColors() = OutlinedTextFieldDefaults.colors(
    focusedBorderColor = WiseColors.Ink,
    unfocusedBorderColor = WiseColors.Ink,
    errorBorderColor = WiseColors.Negative,
    focusedLabelColor = WiseColors.Mute,
    unfocusedLabelColor = WiseColors.Mute,
    focusedTextColor = WiseColors.Ink,
    unfocusedTextColor = WiseColors.Ink,
    cursorColor = WiseColors.Ink,
    errorTextColor = WiseColors.Negative,
)
