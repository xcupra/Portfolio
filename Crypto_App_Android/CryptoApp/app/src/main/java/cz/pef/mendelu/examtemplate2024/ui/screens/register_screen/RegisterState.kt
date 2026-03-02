package cz.pef.mendelu.examtemplate2024.ui.screens.register_screen

sealed class RegistrationState {
    object Initial : RegistrationState()
    object Success : RegistrationState()
    data class Error(val message: String) : RegistrationState()
    object Loading : RegistrationState()
}
