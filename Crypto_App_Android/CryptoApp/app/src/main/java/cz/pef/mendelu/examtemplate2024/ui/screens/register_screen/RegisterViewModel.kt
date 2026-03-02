package cz.pef.mendelu.examtemplate2024.ui.screens.register_screen


import android.util.Log
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.model.User
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.mendelu.examtemplate2024.ui.screens.list_currency.CryptoScreenUI
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class RegisterViewModel @Inject constructor(
    private val userDatabase: IDatabaseRemoteRepository,
    private val storeUser: IStoreCrypto
) : ViewModel() {

    private val _registrationState = MutableStateFlow<RegistrationState>(RegistrationState.Initial)
    val registrationState = _registrationState.asStateFlow()

    fun registerUser(name: String, email: String, password: String) {
        viewModelScope.launch {
            try {
                _registrationState.value = RegistrationState.Loading


                delay(2000) //

                val existingUsers = userDatabase.getUsers().first()

                when {
                    existingUsers.any { it.email == email } -> {
                        _registrationState.value = RegistrationState.Error("Email už existuje")
                    }
                    existingUsers.any { it.name == name } -> {
                        _registrationState.value = RegistrationState.Error("Užívateľské meno už existuje")
                    }
                    else -> {
                        val user = User(
                            id = null,
                            name = name,
                            email = email,
                            password = password,
                            favoriteCrypto = emptyList()
                        )
                        userDatabase.createUser(user)
                        storeUser.saveName(name)
                        storeUser.saveEmail(email)
                        storeUser.savePassword(password)

                        _registrationState.value = RegistrationState.Success
                    }
                }
            } catch (e: Exception) {
                _registrationState.value = RegistrationState.Error(e.message ?: "Registrácia zlyhala")
            }
        }
    }

    fun resetState() {
        _registrationState.value = RegistrationState.Initial
    }
}