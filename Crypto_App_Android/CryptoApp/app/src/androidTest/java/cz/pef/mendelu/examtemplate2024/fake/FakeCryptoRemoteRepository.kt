package cz.pef.mendelu.examtemplate2024.fake

import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoDetail
import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import cz.pef.mendelu.examtemplate2024.connection.Description
import cz.pef.mendelu.examtemplate2024.connection.HistoricalData
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.connection.Images
import cz.pef.mendelu.examtemplate2024.connection.Links
import cz.pef.mendelu.examtemplate2024.mock.ServerMock
import javax.inject.Inject

class FakeCryptoRemoteRepository @Inject constructor(): ICurrencyRemoteRepository{
    override suspend fun getAllCurrencyPrice(): CommunicationResult<List<CryptoCurrencyResult>> {
        return CommunicationResult.Success(
            ServerMock.all
        )
    }

    override suspend fun getAllLocations(): CommunicationResult<List<CryptoLocations>> {
        TODO("Not yet implemented")
    }

    override suspend fun getHistoricalData(
        id: String,
        vs_currency: String,
        from: Long,
        to: Long
    ): CommunicationResult<HistoricalData> {
        return CommunicationResult.Success(
            HistoricalData(
                prices = listOf(
                    listOf(1641024000.0, 46813.21),
                    listOf(1641110400.0, 47722.66),
                    listOf(1641196800.0, 46458.13)
                )
            )
        )
    }

    override suspend fun getCryptoDetails(id: String): CommunicationResult<CryptoDetail> {
        return CommunicationResult.Success(
            CryptoDetail(
                id = "bitcoin",
                symbol = "btc",
                name = "Bitcoin",
                web_slug = "bitcoin",
                hashing_algorithm = "SHA-256",
                categories = listOf("Cryptocurrency", "Layer 1", "Store of Value"),
                description = Description(
                    en = "Bitcoin is the first decentralized cryptocurrency originally described in a 2008 whitepaper by a person or group of people using the name Satoshi Nakamoto."
                ),
                links = Links(
                    homepage = listOf("https://bitcoin.org/", "https://bitcoin.com/"),
                    blockchain_site = listOf(
                        "https://blockchair.com/bitcoin/",
                        "https://btc.com/",
                        "https://btc.tokenview.io/"
                    ),
                    official_forum_url = listOf(
                        "https://bitcointalk.org/",
                        "https://bitcoin.org/en/community"
                    ),
                    whitepaper = "https://bitcoin.org/bitcoin.pdf"
                ),
                block_time_in_minutes = 10,
                image = Images(
                    thumb = "https://assets.coingecko.com/coins/images/1/thumb/bitcoin.png",
                    small = "https://assets.coingecko.com/coins/images/1/small/bitcoin.png",
                    large = "https://assets.coingecko.com/coins/images/1/large/bitcoin.png"
                )
            )
        )
    }
}