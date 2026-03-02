package cz.pef.mendelu.examtemplate2024.ui.screens.detail_currency

import android.util.Log
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.mutableStateOf
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.connection.HistoricalData
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.mendelu.examtemplate2024.ui.screens.list_currency.CryptoScreenUI
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.time.Instant
import java.time.temporal.ChronoUnit
import javax.inject.Inject


@HiltViewModel
class DetailViewModel @Inject constructor(
    private val repository: ICurrencyRemoteRepository,
    private val cryptoStore: IStoreCrypto,
    private val userDatabase: IDatabaseRemoteRepository,
    private val storeUser: IStoreCrypto
): ViewModel() {

    private val _crypto = mutableStateOf<CryptoCurrencyResult?>(null)
    private val _uiState = MutableStateFlow<DetailScreenCryptoUI>(DetailScreenCryptoUI.Loading())
    val uiState = _uiState.asStateFlow()
    private val _historicalData = mutableStateOf<List<Pair<Long,Double>>?>(null)
    private val _isFavorite = mutableStateOf(false)
    val isFavorite: MutableState<Boolean> = _isFavorite

    private val exceptionHandler = CoroutineExceptionHandler { _, throwable ->
        _uiState.value = DetailScreenCryptoUI.Error(throwable.message ?: "Unknown error occurred")
    }

    init {
        loadCryptoData()
    }

    private fun loadCryptoData() {
        viewModelScope.launch(exceptionHandler) {
            try {
                _crypto.value = cryptoStore.getCryptoData.firstOrNull()
                    ?: throw Exception("No crypto data available")

                val cryptoId = _crypto.value?.id
                    ?: throw Exception("Invalid crypto ID")

                val (startTime, endTime) = getUnixTimestamps()

                val historicalResponse = withContext(Dispatchers.IO) {
                    repository.getHistoricalData(cryptoId, "usd", startTime, endTime)
                }

                when(historicalResponse) {
                    is CommunicationResult.Success -> {
                        _historicalData.value = convertListToPair(historicalResponse.data.prices)
                        checkIfFavorite()
                        _uiState.value = DetailScreenCryptoUI.Success(_crypto.value!!, _historicalData.value)
                    }
                    is CommunicationResult.Error -> {
                        _uiState.value = DetailScreenCryptoUI.Error(
                            (historicalResponse.error ?: "Failed to load historical data").toString()
                        )
                    }
                    else -> {
                        _uiState.value = DetailScreenCryptoUI.Error("Unexpected error occurred")
                    }
                }
            } catch (e: Exception) {
                _uiState.value = DetailScreenCryptoUI.Error(e.message ?: "Unknown error occurred")
                Log.e("DetailViewModel", "Error loading crypto data: ${e.message}")
            }
        }
    }

    private suspend fun checkIfFavorite() {
        try {
            val userEmail = storeUser.getEmail.firstOrNull()
                ?: throw Exception("User email not found")
            val userPassword = storeUser.getPassword.firstOrNull()
                ?: throw Exception("User password not found")

            val user = userDatabase.getUser(userEmail, userPassword)
            _isFavorite.value = user?.favoriteCrypto?.contains(_crypto.value?.id) == true
        } catch (e: Exception) {
            Log.e("DetailViewModel", "Error checking favorite status: ${e.message}")
            _isFavorite.value = false
        }
    }

    fun toggleFavorite() {
        viewModelScope.launch(exceptionHandler) {
            try {
                val userEmail = storeUser.getEmail.firstOrNull()
                    ?: throw Exception("User email not found")
                val userPassword = storeUser.getPassword.firstOrNull()
                    ?: throw Exception("User password not found")
                val cryptoId = _crypto.value?.id
                    ?: throw Exception("Crypto ID not found")

                val user = userDatabase.getUser(userEmail, userPassword)
                    ?: throw Exception("User not found")

                val currentFavorites = user.favoriteCrypto.toMutableList()

                if (_isFavorite.value) {
                    currentFavorites.remove(cryptoId)
                } else {
                    currentFavorites.add(cryptoId)
                }

                userDatabase.updateFavoriteCrypto(userEmail, currentFavorites)
                _isFavorite.value = !_isFavorite.value

                Log.d("FavoriteCrypto", "Updated favorites for user $userEmail: $currentFavorites")
            } catch (e: Exception) {
                Log.e("DetailViewModel", "Error toggling favorite: ${e.message}")
                _uiState.value = DetailScreenCryptoUI.Error(e.message ?: "Failed to update favorite status")
            }
        }
    }

    private fun getUnixTimestamps(): Pair<Long, Long> {
        val now = Instant.now()
        val oneYearAgo = now.minus(365, ChronoUnit.DAYS)
        return Pair(oneYearAgo.epochSecond, now.epochSecond)
    }
}

private fun convertListToPair(data: List<List<Double>>): List<Pair<Long, Double>> {
    return data.map { (timestamp, price) ->
        timestamp.toLong() to price
    }
}
