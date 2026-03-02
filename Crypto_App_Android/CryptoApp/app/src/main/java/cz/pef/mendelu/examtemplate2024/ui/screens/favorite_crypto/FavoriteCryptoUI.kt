package cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto

import cz.pef.mendelu.examtemplate2024.model.User


sealed class FavoriteCryptoUI{

    class Loading(): FavoriteCryptoUI()

    class Successes(val crypto: List<FavoriteCryptoData>): FavoriteCryptoUI()

    class ClickedCrypto(): FavoriteCryptoUI()
}