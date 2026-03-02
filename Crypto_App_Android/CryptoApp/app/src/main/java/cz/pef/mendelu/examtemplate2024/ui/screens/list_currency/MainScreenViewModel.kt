package cz.pef.mendelu.examtemplate2024.ui.screens.list_currency

import android.util.Log
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.datastore.dataStore
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Timer
import javax.inject.Inject
import kotlin.concurrent.schedule
import kotlin.time.Duration.Companion.minutes

@HiltViewModel
class MainScreenViewModel @Inject constructor(
    val repository: ICurrencyRemoteRepository, val cryptoStore: IStoreCrypto
) : ViewModel(), CryptoMainScreenAction {

    private val _uiState: MutableStateFlow<CryptoScreenUI> = MutableStateFlow(value = CryptoScreenUI.Loading())
    val uiState: StateFlow<CryptoScreenUI> get() = _uiState.asStateFlow()

    var cryptoCurrency by mutableStateOf<List<CryptoCurrencyResult>?>(null)



    init {

        recompose()



    }


    fun recompose(){
        viewModelScope.launch {

            cryptoStore.saveCryptoData(null)

            val result = withContext(Dispatchers.IO) {
                repository.getAllCurrencyPrice()
            }
            when (result) {
                is CommunicationResult.ConnectionError -> {
                }

                is CommunicationResult.Error -> {}
                is CommunicationResult.Exception -> {

                }

                is CommunicationResult.Success -> {
                    cryptoCurrency = result.data
                    Log.d("currency5", result.data.toString())
                }
            }
            if (cryptoCurrency?.isNotEmpty() == true){

                Log.d("som","tu")
                _uiState.update {
                    CryptoScreenUI.Success(cryptoCurrency!!)
                }
            }
        }
        if (cryptoCurrency?.isNotEmpty() == true){

            Log.d("som","tu")
            _uiState.update {
                CryptoScreenUI.Success(cryptoCurrency!!)
            }
        }
    }

    override fun clickedCurrency(crypto: CryptoCurrencyResult) {
        viewModelScope.launch(Dispatchers.Main) {

            cryptoStore.saveCryptoData(crypto)
            val cryptoData = cryptoStore.getCryptoData.firstOrNull()
            Log.d("cryptostore", cryptoData?.id.toString())
        }
        _uiState.update {
            CryptoScreenUI.CryptoUpdated()
        }
    }


}