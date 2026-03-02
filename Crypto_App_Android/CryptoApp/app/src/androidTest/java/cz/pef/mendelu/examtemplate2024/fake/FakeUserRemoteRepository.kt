package cz.pef.mendelu.examtemplate2024.fake

import cz.pef.mendelu.examtemplate2024.database.IDatabaseRemoteRepository
import cz.pef.mendelu.examtemplate2024.model.User
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import javax.inject.Inject

class FakeUserRemoteRepository@Inject constructor() : IDatabaseRemoteRepository{
    override suspend fun createUser(user: User) {

    }

    override suspend fun getUser(email: String, password: String): User? {
        return  User(
            name = "niekto",
            password = "niekto22",
            email = "niekto@email.com",
            favoriteCrypto = listOf("bitcoin","ethereum")
        )
    }

    override suspend fun getUsers(): Flow<List<User>> {
        val listUsers = listOf(
            User(
                name = "niekto",
                password = "niekto22",
                email = "niekto@email.com",
                favoriteCrypto = listOf("bitcoin, ethereum","xrp")
            )
        )
        return flow { emit(listUsers) }
    }

    override suspend fun updateFavoriteCrypto(email: String, favoriteCrypto: List<String>) {

    }
}