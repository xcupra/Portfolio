package cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto

import android.util.Log
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.mutableStateOf
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject


@HiltViewModel
class FavoriteCryptoScreenViewModel @Inject constructor(
    private var repository: IDatabaseRemoteRepository,
    private var repoCrypto: ICurrencyRemoteRepository,
    private var storage: IStoreCrypto
): ViewModel() {

    private var _uiState = MutableStateFlow<FavoriteCryptoUI>(FavoriteCryptoUI.Loading())
    val uiState = _uiState.asStateFlow()
    var email = mutableStateOf<String?>(null)
    var password = mutableStateOf<String?>(null)

    init {
        viewModelScope.launch {
            storage.getEmail.collect { emailValue ->
                email.value = emailValue
                if (email.value != null && password.value != null) {
                    checkUserCredentials()
                }
            }
        }

        viewModelScope.launch {
            storage.getPassword.collect { passwordValue ->
                password.value = passwordValue
                if (email.value != null && password.value != null) {
                    checkUserCredentials()
                }
            }
        }
    }

    private fun checkUserCredentials() {
        viewModelScope.launch {
            try {
                val user = repository.getUser(email.value!!, password.value!!)
                if (user != null) {
                    val cryptoList = mutableListOf<FavoriteCryptoData>()

                    user.favoriteCrypto.forEach { cryptoId ->
                        when (val result = repoCrypto.getCryptoDetails(cryptoId)) {
                            is CommunicationResult.Success -> {
                                val detail = result.data
                                cryptoList.add(
                                    FavoriteCryptoData(
                                        id = detail.id,
                                        name = detail.name,
                                        image = detail.image?.small,
                                        price = "0.0"
                                    )
                                )
                            }
                            is CommunicationResult.Error -> {
                                Log.e("CryptoLoad", "Error loading crypto $cryptoId: ${result.error}")
                            }
                            is CommunicationResult.ConnectionError -> {
                                Log.e("CryptoLoad", "Connection error loading crypto $cryptoId")
                            }
                            is CommunicationResult.Exception -> {
                                Log.e("CryptoLoad", "Exception loading crypto $cryptoId", result.exception)
                            }
                        }
                    }

                    _uiState.update {
                        FavoriteCryptoUI.Successes(cryptoList)
                    }
                } else {
                    Log.d("user", "user sa nenasiel")
                }
            } catch (e: Exception) {
                Log.e("UserLoad", "Error loading user", e)
            }
        }
    }
    fun saveFavoriteCryptoId(cryptoId: String) {
        viewModelScope.launch {
            try {
                storage.saveFavoriteCryptoId(cryptoId)
                Log.d("CryptoSave", "Crypto ID $cryptoId saved successfully")
            } catch (e: Exception) {
                Log.e("CryptoSave", "Error saving crypto ID", e)
            }
        }
    }
}
