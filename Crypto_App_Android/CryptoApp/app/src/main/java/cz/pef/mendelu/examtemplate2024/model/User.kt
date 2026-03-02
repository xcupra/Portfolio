package cz.pef.mendelu.examtemplate2024.model

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.PrimaryKey
import androidx.room.TypeConverter
import androidx.room.TypeConverters


@Entity(tableName = "user")
@TypeConverters(StringListConverter::class)
data class User(
    @PrimaryKey(autoGenerate = true)
    var id: Long? = null,
    var name: String,
    var password: String,
    var email: String,
    @ColumnInfo(defaultValue = "")
    var favoriteCrypto: List<String> = emptyList()
)

class StringListConverter {
    @TypeConverter
    fun fromString(stringListString: String?): List<String> {
        return stringListString?.split(",")?.filter { it.isNotEmpty() } ?: emptyList()
    }

    @TypeConverter
    fun toString(stringList: List<String>?): String {
        return stringList?.joinToString(separator = ",") ?: ""
    }
}