package cz.pef.mendelu.examtemplate2024.di

import cz.pef.mendelu.examtemplate2024.database.DaoUser
import cz.pef.mendelu.examtemplate2024.database.DatabaseUser
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton


@Module
@InstallIn(SingletonComponent::class)
object DaoModule {

    @Provides
    @Singleton
    fun getDao(database: DatabaseUser): DaoUser {
        return database.tripDao()
    }
}