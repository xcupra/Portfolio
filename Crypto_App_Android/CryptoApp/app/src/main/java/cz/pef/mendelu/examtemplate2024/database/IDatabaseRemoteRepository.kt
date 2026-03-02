package cz.pef.mendelu.examtemplate2024.database


import cz.pef.mendelu.examtemplate2024.model.User
import kotlinx.coroutines.flow.Flow

interface IDatabaseRemoteRepository {

    suspend fun createUser(user: User)

    suspend fun getUser(email: String, password: String): User?

    suspend fun getUsers(): Flow<List<User>>

    suspend fun updateFavoriteCrypto(email: String, favoriteCrypto: List<String>)

}