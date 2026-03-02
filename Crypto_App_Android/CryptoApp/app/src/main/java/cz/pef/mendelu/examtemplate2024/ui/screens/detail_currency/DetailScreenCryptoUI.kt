package cz.pef.mendelu.examtemplate2024.ui.screens.detail_currency

import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult

sealed class DetailScreenCryptoUI {
    data class Loading(val message: String = "") : DetailScreenCryptoUI()
    data class Success(
        val crypto: CryptoCurrencyResult,
        val historical: List<Pair<Long, Double>>?
    ) : DetailScreenCryptoUI()
    data class Error(val message: String) : DetailScreenCryptoUI()
}