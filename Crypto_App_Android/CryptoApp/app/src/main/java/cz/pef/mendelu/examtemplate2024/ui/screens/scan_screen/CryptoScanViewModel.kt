package cz.pef.mendelu.examtemplate2024.ui.screens.scan_screen

import android.util.Log
import androidx.camera.core.ExperimentalGetImage
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class CryptoScanViewModel @Inject constructor(
    private val repository: ICurrencyRemoteRepository,
    private val cryptoStore: IStoreCrypto
) : ViewModel() {

    private val _uiState = MutableStateFlow<CryptoScanState>(CryptoScanState.Initial)
    val uiState = _uiState.asStateFlow()

    private var processingJob: Job? = null

    fun onCryptoDetected(cryptoName: String) {
        if (_uiState.value !is CryptoScanState.Success) {
            processingJob?.cancel()
            processingJob = viewModelScope.launch {
                _uiState.value = CryptoScanState.Loading
                try {
                    cryptoStore.saveFavoriteCryptoId(cryptoName)
                    when (val result = repository.getCryptoDetails(cryptoName)) {
                        is CommunicationResult.Success -> _uiState.value =
                            CryptoScanState.Success(result.data)
                        else -> _uiState.value =
                            CryptoScanState.Error("Failed to load cryptocurrency details")
                    }
                } catch (e: Exception) {
                    _uiState.value =
                        CryptoScanState.Error(e.message ?: "An unexpected error occurred")
                }
            }
        }
    }

    fun resetState() {
        processingJob?.cancel()
        processingJob = null
        _uiState.value = CryptoScanState.Initial
    }

    override fun onCleared() {
        super.onCleared()
        processingJob?.cancel()
    }
}






/*@HiltViewModel
class CryptoScanViewModel @Inject constructor(
    private val repository: ICurrencyRemoteRepository,
    private val cryptoStore: IStoreCrypto
) : ViewModel() {
    private val _uiState = MutableStateFlow<CryptoScanState>(CryptoScanState.Initial)
    val uiState = _uiState.asStateFlow()

    private var processingJob: Job? = null

    fun onCryptoDetected(cryptoName: String) {
        if (_uiState.value !is CryptoScanState.Success) {  // Pridaná kontrola stavu
            processingJob?.cancel()
            processingJob = viewModelScope.launch {
                try {
                    cryptoStore.saveFavoriteCryptoId(cryptoName)
                    when (val result = repository.getCryptoDetails(cryptoName)) {
                        is CommunicationResult.Success -> {
                            _uiState.value = CryptoScanState.Success(result.data)
                        }
                        else -> {
                            _uiState.value = CryptoScanState.Error("Failed to load data")
                        }
                    }
                } catch (e: Exception) {
                    _uiState.value = CryptoScanState.Error(e.message ?: "Unknown error")
                }
            }
        }
    }

    fun resetState() {
        processingJob?.cancel()
        processingJob = null
        _uiState.value = CryptoScanState.Initial
    }

    override fun onCleared() {
        super.onCleared()
        processingJob?.cancel()
    }
}*/
