package cz.pef.mendelu.examtemplate2024.di

import android.content.Context
import cz.pef.mendelu.examtemplate2024.database.DatabaseUser
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton


@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun getDatabase(@ApplicationContext context: Context): DatabaseUser{
        return DatabaseUser.getDatabase(context = context)
    }
}