package cz.pef.mendelu.examtemplate2024.database

import cz.pef.mendelu.examtemplate2024.model.User
import kotlinx.coroutines.flow.Flow
import javax.inject.Inject

class DatabaseRemoteRepositoryImpl @Inject constructor(private val dao: DaoUser): IDatabaseRemoteRepository {

    override suspend fun createUser(user: User) {
        dao.createUser(user)
    }

    override suspend fun getUser(email: String, password: String): User? {
        return dao.getUser(email, password)
    }

    override suspend fun updateFavoriteCrypto(email: String, favoriteCrypto: List<String>) {
        dao.updateFavoriteCrypto(email,favoriteCrypto)
    }

    override suspend fun getUsers(): Flow<List<User>> {
        return dao.getUsers()
    }
}