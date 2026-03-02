package cz.pef.mendelu.examtemplate2024.navigation

import androidx.lifecycle.Lifecycle
import androidx.navigation.NavController

class NavigationRouterImpl(private val navController: NavController) : INavigationRouter {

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