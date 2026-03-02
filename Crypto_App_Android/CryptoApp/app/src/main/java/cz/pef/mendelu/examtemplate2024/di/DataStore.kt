package cz.pef.mendelu.examtemplate2024.di

import android.content.Context
import cz.pef.mendelu.examtemplate2024.ui.dataStore.IStoreCrypto
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object DataStoreModule {

    @Provides
    @Singleton
    fun provideStoreLogin(@ApplicationContext context: Context): StoreCrypto {
        return StoreCrypto.getInstance(context)
    }

    @Provides
    @Singleton
    fun provideIStoreCrypto(storeCrypto: StoreCrypto): IStoreCrypto {
        return storeCrypto
    }
}