package cz.pef.mendelu.examtemplate2024.database

import androidx.room.Dao
import androidx.room.Insert
import cz.pef.mendelu.examtemplate2024.model.User
import androidx.room.Query
import kotlinx.coroutines.flow.Flow


@Dao
interface DaoUser {

    @Insert
    suspend fun createUser(user: User)

    @Query("SELECT * FROM user WHERE email = :email AND password = :password LIMIT 1")
    suspend fun getUser(email: String, password: String): User?

    @Query("Select * from user")
    fun getUsers(): Flow<List<User>>

    @Query("UPDATE user SET favoriteCrypto = :favoriteCrypto WHERE email = :email")
    suspend fun updateFavoriteCrypto(email: String, favoriteCrypto: List<String>)
}