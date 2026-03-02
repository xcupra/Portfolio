package cz.pef.mendelu.examtemplate2024.ui.elements

import android.media.Image
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector


data class BottomNavigationItem(
    val selectedItem: Int,
    val destination: String,
)