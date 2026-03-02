package cz.pef.mapapplication2024.map

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import com.google.android.gms.maps.GoogleMap
import com.google.android.gms.maps.model.BitmapDescriptorFactory
import com.google.android.gms.maps.model.MarkerOptions
import com.google.maps.android.clustering.Cluster
import com.google.maps.android.clustering.ClusterManager
import com.google.maps.android.clustering.view.DefaultClusterRenderer
import cz.pef.mendelu.examtemplate2024.R
import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations



class CustomMapRenderer(
    val context: Context,
    val googleMap: GoogleMap,
    val clusterManager: ClusterManager<CryptoLocations>
) : DefaultClusterRenderer<CryptoLocations>(context, googleMap, clusterManager) {

    override fun shouldRenderAsCluster(cluster: Cluster<CryptoLocations>): Boolean {
        return cluster.size > 2
    }

    override fun onBeforeClusterItemRendered(item: CryptoLocations, markerOptions: MarkerOptions) {
        val result = when(item.type) {
            "podnik" -> R.drawable.location
            "bankomat" -> R.drawable.atm
            else -> R.drawable.location
        }

        val drawable = ContextCompat.getDrawable(context, result)
        val originalBitmap = Bitmap.createBitmap(
            drawable!!.intrinsicWidth,
            drawable.intrinsicHeight,
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(originalBitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)


        val resizedBitmap = Bitmap.createScaledBitmap(originalBitmap, 100, 100, true)


        val icon = BitmapDescriptorFactory.fromBitmap(resizedBitmap)
        markerOptions.icon(icon)

        originalBitmap.recycle()
    }
}