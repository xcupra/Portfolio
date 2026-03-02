package cz.pef.mendelu.examtemplate2024.ui.screens.login_screen

import android.util.Log
import androidx.compose.runtime.collectAsState
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class LoginViewModel @Inject constructor(
    private val userDatabase: IDatabaseRemoteRepository,
    private val storeUser: IStoreCrypto
) : ViewModel() {

    private val _loginState = MutableStateFlow<LoginState>(LoginState.Initial)
    val loginState = _loginState.asStateFlow()

    init {
        viewModelScope.launch {
            // Kontrola či je užívateľ už prihlásený
            val savedEmail = storeUser.getEmail.firstOrNull()
            val savedPassword = storeUser.getPassword.firstOrNull()

            userDatabase.getUsers().collect{
                it.forEach {
                    Log.d("user email tu", it.email)
                }
            }
            userDatabase.getUsers().collect { it ->
                if(it.isEmpty()){
                    Log.d("prazdny", "prazdny pole userov")
                }else {
                    it.forEach { item ->
                        Log.d("User", item.password + " " + item.email)
                    }
                }

            }

            if (!savedEmail.isNullOrEmpty() && !savedPassword.isNullOrEmpty()) {
                _loginState.value = LoginState.Success
            }
        }
    }

    fun loginUser(email: String, password: String) {
        viewModelScope.launch {
            try {
                _loginState.value = LoginState.Loading

                val user = userDatabase.getUser(email, password)
                if (user != null) {
                    Log.d("user email", user.name.toString())
                }
                if (user != null) {
                    // Uloženie do DataStore
                    storeUser.saveEmail(email)
                    storeUser.savePassword(password)
                    storeUser.saveName(user.name)

                    _loginState.value = LoginState.Success
                } else {
                    _loginState.value = LoginState.Error("Nesprávny email alebo heslo")
                }
            } catch (e: Exception) {
                _loginState.value = LoginState.Error(e.message ?: "Prihlásenie zlyhalo")
            }
        }
    }

    fun resetState() {
        _loginState.value = LoginState.Initial
    }
}

