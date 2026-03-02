package cz.pef.mendelu.examtemplate2024.fake

import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.mock.ServerMock
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flow
import javax.inject.Inject

class FakeCryptoStore @Inject constructor() : IStoreCrypto {
    private val cryptoData = MutableStateFlow<CryptoCurrencyResult?>(ServerMock.all.get(0))
    private val name = MutableStateFlow<String?>("niekto")
    private val email = MutableStateFlow<String?>("niekto@niekto.com")
    private val password = MutableStateFlow<String?>("niekto")
    private val id = MutableStateFlow<String?>("niekto")

    override suspend fun saveCryptoData(data: CryptoCurrencyResult?) {
        cryptoData.value = data
    }

    override val getCryptoData: Flow<CryptoCurrencyResult?> = cryptoData
    override val getName: Flow<String?> = name
    override val getEmail: Flow<String?> = email
    override val getPassword: Flow<String?> = password
    override val getFavoriteCryptoID: Flow<String?> = id

    override suspend fun saveName(name: String) {
        this.name.value = name
    }

    override suspend fun saveEmail(email: String) {
        this.email.value = email
    }

    override suspend fun savePassword(password: String) {
        this.password.value = password
    }

    override suspend fun saveFavoriteCryptoId(id: String) {
        this.id.value = id
    }
}