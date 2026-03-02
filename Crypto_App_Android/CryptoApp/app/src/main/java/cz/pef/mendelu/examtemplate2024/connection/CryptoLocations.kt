package cz.pef.mendelu.examtemplate2024.connection

import com.google.android.gms.maps.model.LatLng
import com.google.maps.android.clustering.ClusterItem
import java.io.Serializable

data class CryptoLocations(
    val name: String?,
    val latitude: Double?,
    val longitude: Double?,
    val type: String?,
    val cryptocurrencies: List<String>?
): Serializable, ClusterItem {

    override fun getPosition(): LatLng {
        return LatLng(latitude ?: 0.0, longitude ?: 0.0)
    }

    override fun getTitle(): String? {
        return name.toString()
    }

    override fun getSnippet(): String? {
        return type.toString()
    }

    override fun getZIndex(): Float? {
        return 0.0f
    }
}