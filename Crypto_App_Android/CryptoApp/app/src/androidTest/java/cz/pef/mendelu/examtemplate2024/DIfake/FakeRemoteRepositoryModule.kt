package cz.pef.mendelu.examtemplate2024.DIfake

import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import cz.pef.mendelu.examtemplate2024.connection.CurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.connection.HistoricalData
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.di.DatabaseRepositoryModule
import cz.pef.mendelu.examtemplate2024.di.RemoteRepositoryModule
import cz.pef.mendelu.examtemplate2024.fake.FakeCryptoRemoteRepository
import dagger.Binds
import dagger.Module
import dagger.hilt.components.SingletonComponent
import dagger.hilt.testing.TestInstallIn


@Module
@TestInstallIn(
    components = [SingletonComponent::class],
    replaces = [RemoteRepositoryModule::class]
)
abstract class FakeRemoteRepositoryModule {

    @Binds
    abstract fun provideCryptoRemoteRepository(service: FakeCryptoRemoteRepository): ICurrencyRemoteRepository

}