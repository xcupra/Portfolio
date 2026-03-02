package cz.pef.mendelu.examtemplate2024.Test

import androidx.navigation.NavController
import androidx.navigation.NavHostController
import cz.pef.mendelu.examtemplate2024.navigation.Destination
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter

class TestNavigationRouter(private val navController: NavHostController) : INavigationRouter {
    override fun getNavController(): NavController = navController

    override fun navigateToListCryptoScreen() {
        navController.navigate(Destination.CryptoMainScreen.route)
    }

    override fun navigateToDetailScreen() {
        navController.navigate(Destination.DetailCryptoScreen.route)
    }

    override fun navigateToMapScreen() {
        navController.navigate(Destination.MapScreen.route)
    }

    override fun navigateToRegisterScreen() {
        navController.navigate(Destination.RegisterScreen.route)
    }

    override fun navigateToLoginScreen() {
        navController.navigate(Destination.LoginScreen.route)
    }

    override fun navigateToFavoriteCryptoScreen() {
        navController.navigate(Destination.FavoriteCryptoScreen.route)
    }

    override fun navigateToFavoriteCryptoDetailScreen() {
        navController.navigate(Destination.FavoriteCryptoDetailScreen.route)
    }

    override fun navigateToScanCryptoScreen() {
        navController.navigate(Destination.ScanCryptoScreen.route)
    }

    override fun returnBack() {
        navController.popBackStack()
    }
}