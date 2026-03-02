package cz.pef.mendelu.examtemplate2024.di


import cz.pef.mendelu.examtemplate2024.connection.CurrencyApi
import cz.pef.mendelu.examtemplate2024.connection.CurrencyRemoteRepository
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object RemoteRepositoryModule {

    @Provides
    @Singleton
    fun providePetsRepository(cryptoApi: CurrencyApi): ICurrencyRemoteRepository {
        return CurrencyRemoteRepository(cryptoApi)
    }

}
