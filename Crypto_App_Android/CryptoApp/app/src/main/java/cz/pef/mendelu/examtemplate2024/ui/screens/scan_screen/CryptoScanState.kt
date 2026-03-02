package cz.pef.mendelu.examtemplate2024.ui.screens.scan_screen

import cz.pef.mendelu.examtemplate2024.connection.CryptoDetail

sealed class CryptoScanState {
    object Initial : CryptoScanState()
    object Loading : CryptoScanState()
    data class Success(val cryptoDetail: CryptoDetail) : CryptoScanState()
    data class Error(val message: String) : CryptoScanState()
}