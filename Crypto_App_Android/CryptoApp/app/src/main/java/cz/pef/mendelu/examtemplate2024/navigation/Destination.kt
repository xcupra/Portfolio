package cz.pef.mendelu.examtemplate2024.navigation

sealed class Destination(
    val route: String
){
    object CryptoMainScreen : Destination(route = "crypto_main")
    object DetailCryptoScreen : Destination(route = "crypto_detail")
    object MapScreen: Destination(route = "map_screen")
    object RegisterScreen: Destination(route = "register_screen")
    object LoginScreen: Destination(route = "login_screen")
    object FavoriteCryptoScreen: Destination(route = "favorite_crypto_screen")
    object FavoriteCryptoDetailScreen: Destination(route = "favorite_crypto_detail_screen")
    object ScanCryptoScreen: Destination(route = "scan_crypto_screen")
}
