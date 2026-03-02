package cz.pef.mendelu.examtemplate2024.navigation

import FavoriteCryptoDetailScreen
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import cz.pef.mendelu.examtemplate2024.ui.screens.detail_currency.DetailCryptoScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto.FavoriteCryptoScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.list_currency.CryptoMainScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.LoginScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.map_screen.MarkerClusterScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.register_screen.RegisterScreen
import cz.pef.mendelu.examtemplate2024.ui.screens.scan_screen.CryptoScanScreen


@ExperimentalFoundationApi
@Composable
fun NavGraph(
    navController: NavHostController = rememberNavController(),
    navigation: INavigationRouter = remember { NavigationRouterImpl(navController) },
    startDestination: String
) {

    NavHost(
        navController = navController,
        startDestination = startDestination){

        composable(Destination.CryptoMainScreen.route) {
            CryptoMainScreen(navigation = navigation)
        }

        composable(
            route = "crypto_detail",
            enterTransition = { fadeIn() },
            exitTransition = { fadeOut() }
        ) {
            DetailCryptoScreen(navigation = navigation)
        }
        composable(Destination.MapScreen.route){
            MarkerClusterScreen(navigation = navigation)
        }
        composable(Destination.RegisterScreen.route){
            RegisterScreen(navigation = navigation)
        }
        
        composable(Destination.LoginScreen.route){
            LoginScreen(navigation = navigation)
        }
        composable(Destination.FavoriteCryptoScreen.route){
            FavoriteCryptoScreen(navigation = navigation)
        }
        composable(Destination.FavoriteCryptoDetailScreen.route){
            FavoriteCryptoDetailScreen(navigation = navigation)
        }
        composable(Destination.ScanCryptoScreen.route){
            CryptoScanScreen(navigation = navigation)
        }
    }
}
