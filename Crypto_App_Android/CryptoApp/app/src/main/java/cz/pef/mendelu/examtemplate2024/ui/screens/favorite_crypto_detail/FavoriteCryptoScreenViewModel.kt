package cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto_detail

import androidx.compose.runtime.mutableStateOf
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoDetail
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class FavoriteCryptoScreenViewModel @Inject constructor(
    private val repository: ICurrencyRemoteRepository,
    private val cryptoStore: IStoreCrypto
): ViewModel() {

    private var _uiState = MutableStateFlow<FavoriteCryptoDetailUI>(FavoriteCryptoDetailUI.Loading)
    val uiState = _uiState.asStateFlow()

    private var _cryptoDetail = mutableStateOf<CryptoDetail?>(null)

    init {
        viewModelScope.launch {
            cryptoStore.getFavoriteCryptoID.collect { cryptoId ->
                cryptoId?.let { id ->
                    when (val result = repository.getCryptoDetails(id)) {
                        is CommunicationResult.Success -> {
                            _cryptoDetail.value = result.data
                            _uiState.update {
                                FavoriteCryptoDetailUI.Success(result.data)
                            }
                        }
                        is CommunicationResult.Error -> {
                            _uiState.update { FavoriteCryptoDetailUI.Error("Failed to load crypto details") }
                        }
                        is CommunicationResult.ConnectionError -> {
                            _uiState.update { FavoriteCryptoDetailUI.Error("Connection error") }
                        }
                        is CommunicationResult.Exception -> {
                            _uiState.update { FavoriteCryptoDetailUI.Error("An error occurred") }
                        }
                    }
                }
            }

        }

    }

    fun resetId(){
        viewModelScope.launch {
            cryptoStore.saveFavoriteCryptoId("")
        }
    }

}