package cz.pef.mendelu.examtemplate2024.connection

import cz.pef.mendelu.examtemplate2024.BuildConfig
import retrofit2.Response
import retrofit2.http.GET
import retrofit2.http.Headers
import retrofit2.http.Path
import retrofit2.http.Query

interface CurrencyApi {

    @Headers(
        "Content-Type: application/json",
        "x-cg-demo-api-key: ${BuildConfig.API_KEY}"
    )
    @GET("coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false&precision=full")
    suspend fun getAllCurrencyPrice(): Response<List<CryptoCurrencyResult>>

    @Headers(
        "Content-Type: application/json",
        "x-cg-demo-api-key: ${BuildConfig.API_KEY}"
    )
    @GET("https://user.mendelu.cz/xcupra/CryptoLocations.json")
    suspend fun getAllLocations(): Response<List<CryptoLocations>>


    @Headers(
        "Content-Type: application/json",
        "x-cg-demo-api-key: ${BuildConfig.API_KEY}"

    )
    @GET("coins/{id_coin}/market_chart/range")
    suspend fun getHistoricalData(
        @Path("id_coin") id: String,
        @Query("vs_currency") vs_currency: String = "usd",
        @Query("from") from: Long,
        @Query("to") to: Long
    ): Response<HistoricalData>

    @Headers(
        "Content-Type: application/json",
        "x-cg-demo-api-key: ${BuildConfig.API_KEY}"
    )
    @GET("coins/{id_coin}")
    suspend fun getCryptoDetails(
        @Path("id_coin") id: String,
    ): Response<CryptoDetail>

}