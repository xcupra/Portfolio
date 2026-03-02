package cz.pef.va2_2024_petstore.ui.dataStore

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import com.google.gson.Gson
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.Flow
import javax.inject.Inject

class StoreCrypto @Inject constructor(private val context: Context): IStoreCrypto {

    companion object {
        private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "crypto_settings")

        val CRYPTO_DATA = stringPreferencesKey("crypto_data")
        val NAME_key = stringPreferencesKey("name")
        val EMAIL_key = stringPreferencesKey("email")
        val PASSWORD_key = stringPreferencesKey("password")
        val FAVORITE_CRYPTO_ID = stringPreferencesKey("favoriteCryptoId")

        @Volatile
        private var INSTANCE: StoreCrypto? = null

        fun getInstance(context: Context): StoreCrypto {
            return INSTANCE ?: synchronized(this) {
                INSTANCE ?: StoreCrypto(context.applicationContext).also {
                    INSTANCE = it
                }
            }
        }
    }

    override suspend fun saveCryptoData(cryptoData: CryptoCurrencyResult?) {
        val jsonData = Gson().toJson(cryptoData)
        context.dataStore.edit { preferences ->
            preferences[CRYPTO_DATA] = jsonData
        }
    }

    override val getCryptoData: Flow<CryptoCurrencyResult?> = context.dataStore.data
        .map { preferences ->
            val jsonData = preferences[CRYPTO_DATA]
            if (jsonData != null) {
                Gson().fromJson(jsonData, CryptoCurrencyResult::class.java)
            } else {
                null
            }
        }

    override val getName: Flow<String?> = context.dataStore.data
        .map { preferences ->
            preferences[NAME_key]
        }

    override val getEmail: Flow<String?> = context.dataStore.data
        .map { preferences ->
            preferences[EMAIL_key]
        }

    override val getPassword: Flow<String?> = context.dataStore.data
        .map { preferences ->
            preferences[PASSWORD_key]
        }
    override val getFavoriteCryptoID: Flow<String?> = context.dataStore.data
        .map { preferences ->
            preferences[FAVORITE_CRYPTO_ID]

        }

    override suspend fun saveName(name: String) {
        context.dataStore.edit { preferences ->
            preferences[NAME_key] = name
        }
    }

    override suspend fun saveEmail(email: String) {
        context.dataStore.edit { preferences ->
            preferences[EMAIL_key] = email
        }
    }

    override suspend fun savePassword(password: String) {
        context.dataStore.edit { preferences ->
            preferences[PASSWORD_key] = password
        }
    }

    override suspend fun saveFavoriteCryptoId(id: String) {
        context.dataStore.edit { preferences ->
            preferences[FAVORITE_CRYPTO_ID] = id
        }
    }


}
