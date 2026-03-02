package cz.pef.mendelu.examtemplate2024.di

import cz.pef.mendelu.examtemplate2024.database.DaoUser
import cz.pef.mendelu.examtemplate2024.database.DatabaseRemoteRepositoryImpl
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton


@Module
@InstallIn(SingletonComponent::class)
object DatabaseRepositoryModule {

    @Provides
    @Singleton
    fun getRepository(dao: DaoUser): IDatabaseRemoteRepository{
        return DatabaseRemoteRepositoryImpl(dao)
    }
}