package cz.pef.mendelu.examtemplate2024.ui.dataStore

import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import kotlinx.coroutines.flow.Flow

interface IStoreCrypto {
        suspend fun saveCryptoData(cryptoData: CryptoCurrencyResult?)
        val getCryptoData: Flow<CryptoCurrencyResult?>

        val getName: Flow<String?>
        val getEmail: Flow<String?>
        val getPassword: Flow<String?>
        val getFavoriteCryptoID: Flow<String?>

        suspend fun saveName(name: String)
        suspend fun saveEmail(email: String)
        suspend fun savePassword(password: String)
        suspend fun saveFavoriteCryptoId(id: String)


}