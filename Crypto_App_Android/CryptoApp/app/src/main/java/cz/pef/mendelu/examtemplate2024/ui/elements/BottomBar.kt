package cz.pef.mendelu.examtemplate2024.ui.elements

import androidx.compose.foundation.Image
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.magnifier
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Refresh
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.navigation.NavBackStackEntry
import androidx.navigation.NavController
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import cz.pef.mendelu.examtemplate2024.R

import cz.pef.mendelu.examtemplate2024.navigation.Destination
import cz.pef.mendelu.examtemplate2024.ui.theme.HalfMargin


@Composable
fun BottomBar(
    navController: NavController,
    indexPicked: Int?,
    modifier: Modifier? = null
) {
    val darkBlue = Color(0xFF1A237E)
    val items = listOf<BottomNavigationItem>(
        BottomNavigationItem(
            selectedItem = R.drawable.home,
            destination = Destination.CryptoMainScreen.route
        ),
        BottomNavigationItem(
            selectedItem =  R.drawable.heart,
            destination = Destination.FavoriteCryptoScreen.route

        ),
        BottomNavigationItem(
            selectedItem =  R.drawable.map,
            destination = Destination.MapScreen.route

        ),
        BottomNavigationItem(
            selectedItem =  R.drawable.camera,
            destination = Destination.ScanCryptoScreen.route

        )
    )

    NavigationBar(
        containerColor = darkBlue,
        modifier = Modifier
            .clip(RoundedCornerShape(20.dp))
            .padding(bottom = HalfMargin())
            .border(
                width = 2.dp,
                color = Color.White,
                shape = RoundedCornerShape(20.dp)
            )
    ) {
        items.forEachIndexed { index, item ->
            NavigationBarItem(
                selected = index == indexPicked,
                onClick = { navController.navigate(item.destination) },
                icon = {
                    Image(
                        painter = painterResource(id = item.selectedItem),
                        contentDescription = null,
                        modifier = Modifier.size(35.dp),
                        colorFilter = ColorFilter.tint(Color.White)
                    )
                }
            )
        }
    }
}

