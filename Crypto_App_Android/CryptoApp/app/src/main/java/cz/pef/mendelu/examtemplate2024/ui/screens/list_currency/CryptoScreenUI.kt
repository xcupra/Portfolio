package cz.pef.mendelu.examtemplate2024.ui.screens.list_currency

import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult

sealed class CryptoScreenUI{

    class Loading(): CryptoScreenUI()

    class Success(val currencies: List<CryptoCurrencyResult>): CryptoScreenUI()

    class CryptoUpdated():CryptoScreenUI()


}