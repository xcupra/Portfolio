package cz.pef.mendelu.examtemplate2024.ui.screens.list_currency

import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult

interface CryptoMainScreenAction {

    fun clickedCurrency(crypto: CryptoCurrencyResult)
}