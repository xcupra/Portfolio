package cz.pef.mendelu.examtemplate2024.database

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import cz.pef.mendelu.examtemplate2024.model.StringListConverter
import cz.pef.mendelu.examtemplate2024.model.User


@Database(entities = [User::class], version = 5, exportSchema = true)
@TypeConverters( StringListConverter::class)
abstract class DatabaseUser : RoomDatabase(){

    abstract fun tripDao(): DaoUser

    companion object {
        private var INSTANCE: DatabaseUser? = null

        fun getDatabase(context: Context): DatabaseUser {
            if (INSTANCE == null) {
                synchronized(DatabaseUser::class.java) {
                    if (INSTANCE == null) {
                        INSTANCE = Room.databaseBuilder(
                            context.applicationContext,
                            DatabaseUser::class.java, "user"
                        ).addMigrations(MIGRATION_1_2, MIGRATION_2_3, MIGRATION_3_4, MIGRATION_4_5).build()
                    }
                }
            }
            return INSTANCE!!
        }
        private val MIGRATION_1_2 = object : Migration(1, 2) {
            override fun migrate(database: SupportSQLiteDatabase) {

            }
        }

        private val MIGRATION_2_3 = object : Migration(2, 3) {
            override fun migrate(database: SupportSQLiteDatabase) {

            }
        }

        private val MIGRATION_3_4 = object : Migration(3, 4) {
            override fun migrate(database: SupportSQLiteDatabase) {

            }
        }
        private val MIGRATION_4_5 = object : Migration(4, 5) {
            override fun migrate(database: SupportSQLiteDatabase) {

            }
        }

    }
}