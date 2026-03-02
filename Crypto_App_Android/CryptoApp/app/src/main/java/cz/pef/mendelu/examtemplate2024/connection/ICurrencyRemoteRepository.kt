package cz.pef.mendelu.examtemplate2024.connection

interface ICurrencyRemoteRepository: IBaseRemoteRepository {

    suspend fun getAllCurrencyPrice():CommunicationResult<List<CryptoCurrencyResult>>
    suspend fun getAllLocations(): CommunicationResult<List<CryptoLocations>>
    suspend fun getHistoricalData(id: String, vs_currency: String,from: Long, to: Long): CommunicationResult<HistoricalData>
    suspend fun getCryptoDetails(id: String): CommunicationResult<CryptoDetail>

}