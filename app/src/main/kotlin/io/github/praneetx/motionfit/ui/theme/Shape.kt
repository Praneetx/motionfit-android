package io.github.praneetx.motionfit.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.dp

/** res/values/dimens.xml radii: 8dp small, 12dp input, 16dp medium, 24dp card/button. */
val MotionfitShapes = Shapes(
    extraSmall = RoundedCornerShape(WiseDimens.RadiusSm),
    small = RoundedCornerShape(WiseDimens.RadiusMd),
    medium = RoundedCornerShape(WiseDimens.RadiusLg),
    large = RoundedCornerShape(WiseDimens.RadiusXl),
    extraLarge = RoundedCornerShape(WiseDimens.RadiusXl),
)

/** Fully rounded geometry for the floating nav and segmented controls. */
val WisePillShape = RoundedCornerShape(percent = 50)
