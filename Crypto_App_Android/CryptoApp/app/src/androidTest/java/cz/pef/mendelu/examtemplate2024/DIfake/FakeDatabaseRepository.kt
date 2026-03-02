package cz.pef.mendelu.examtemplate2024.DIfake

import cz.pef.mendelu.examtemplate2024.database.DatabaseRemoteRepositoryImpl
import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.di.DatabaseRepositoryModule
import cz.pef.mendelu.examtemplate2024.fake.FakeUserRemoteRepository
import cz.pef.mendelu.examtemplate2024.model.User
import dagger.Binds
import dagger.Module
import dagger.hilt.components.SingletonComponent
import dagger.hilt.testing.TestInstallIn
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import javax.inject.Singleton

@Module
@TestInstallIn(
    components = [SingletonComponent::class],
    replaces = [DatabaseRepositoryModule::class]
)
abstract class FakeDatabaseRepository {
    @Binds
    @Singleton
    abstract fun provideDatabaseRepository(fakeRepo: FakeUserRemoteRepository): IDatabaseRemoteRepository
}