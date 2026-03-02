package cz.pef.mendelu.examtemplate2024.ui.screens.login_screen

sealed class LoginState {
    object Initial : LoginState()
    object Loading : LoginState()
    object Success : LoginState()
    data class Error(val message: String) : LoginState()
}