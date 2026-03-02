package cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto_detail

import cz.pef.mendelu.examtemplate2024.connection.CryptoDetail
import cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto.FavoriteCryptoUI

sealed class FavoriteCryptoDetailUI {
    object Loading : FavoriteCryptoDetailUI()
    data class Success(val cryptoDetail: CryptoDetail) : FavoriteCryptoDetailUI()
    data class Error(val message: String) : FavoriteCryptoDetailUI()
}