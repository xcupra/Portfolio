package cz.pef.mendelu.examtemplate2024.navigation

import androidx.navigation.NavController

interface INavigationRouter {
    fun getNavController(): NavController
    fun navigateToListCryptoScreen()
    fun navigateToDetailScreen()
    fun navigateToMapScreen()
    fun navigateToRegisterScreen()
    fun navigateToLoginScreen()
    fun navigateToFavoriteCryptoScreen()
    fun navigateToFavoriteCryptoDetailScreen()
    fun navigateToScanCryptoScreen()
    fun returnBack()
}