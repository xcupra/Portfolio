package cz.pef.mendelu.examtemplate2024.DIfake

import cz.pef.mendelu.examtemplate2024.di.DataStoreModule
import cz.pef.mendelu.examtemplate2024.di.DatabaseRepositoryModule
import cz.pef.mendelu.examtemplate2024.fake.FakeCryptoStore
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.Binds
import dagger.Module
import dagger.Provides
import dagger.hilt.components.SingletonComponent
import dagger.hilt.testing.TestInstallIn
import javax.inject.Singleton


@Module
@TestInstallIn(
    components = [SingletonComponent::class],
    replaces = [DataStoreModule::class]
)
object FakeCryptoStorage {
    @Provides
    @Singleton
    fun provideFakeStoreCrypto(): IStoreCrypto {
        return FakeCryptoStore()
    }
}