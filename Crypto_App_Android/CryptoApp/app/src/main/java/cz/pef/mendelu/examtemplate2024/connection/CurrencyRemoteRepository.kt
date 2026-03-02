package cz.pef.mendelu.examtemplate2024.connection

import retrofit2.Response
import java.net.SocketTimeoutException
import java.net.UnknownHostException
import javax.inject.Inject

class CurrencyRemoteRepository @Inject constructor(private val currencyApi: CurrencyApi): ICurrencyRemoteRepository {
    override suspend fun getAllCurrencyPrice(): CommunicationResult<List<CryptoCurrencyResult>> {
        try {
            val call: Response<List<CryptoCurrencyResult>> = currencyApi.getAllCurrencyPrice()
            return handleResponse(call)
        }  catch (ex: UnknownHostException){
            return CommunicationResult.Exception(ex)
        } catch (ex: SocketTimeoutException){
            return CommunicationResult.ConnectionError()
        } catch (ex: Exception) {
            return CommunicationResult.Exception(ex)
        }
    }

    override suspend fun getAllLocations(): CommunicationResult<List<CryptoLocations>> {
        try {
            val call: Response<List<CryptoLocations>> = currencyApi.getAllLocations()
            return handleResponse(call)
        }  catch (ex: UnknownHostException){
            return CommunicationResult.Exception(ex)
        } catch (ex: SocketTimeoutException){
            return CommunicationResult.ConnectionError()
        } catch (ex: Exception) {
            return CommunicationResult.Exception(ex)
        }
    }

    override suspend fun getHistoricalData(
        id: String,
        vs_currency: String,
        from: Long,
        to: Long
    ): CommunicationResult<HistoricalData> {
        try {
            val call: Response<HistoricalData> = currencyApi.getHistoricalData(id,vs_currency,from, to)
            return handleResponse(call)
        }  catch (ex: UnknownHostException){
            return CommunicationResult.Exception(ex)
        } catch (ex: SocketTimeoutException){
            return CommunicationResult.ConnectionError()
        } catch (ex: Exception) {
            return CommunicationResult.Exception(ex)
        }
    }

    override suspend fun getCryptoDetails(id: String): CommunicationResult<CryptoDetail> {
        try {
            val call: Response<CryptoDetail> = currencyApi.getCryptoDetails(id)
            return handleResponse(call)
        }  catch (ex: UnknownHostException){
            return CommunicationResult.Exception(ex)
        } catch (ex: SocketTimeoutException){
            return CommunicationResult.ConnectionError()
        } catch (ex: Exception) {
            return CommunicationResult.Exception(ex)
        }
    }
}