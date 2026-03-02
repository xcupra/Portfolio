package cz.pef.mendelu.examtemplate2024.ui.screens

import androidx.compose.ui.graphics.Color



fun Color.lighter(factor: Float = 0.3f): Color {
        return Color(
            red = red + (1f - red) * factor,
            green = green + (1f - green) * factor,
            blue = blue + (1f - blue) * factor,
            alpha = alpha
        )
}
