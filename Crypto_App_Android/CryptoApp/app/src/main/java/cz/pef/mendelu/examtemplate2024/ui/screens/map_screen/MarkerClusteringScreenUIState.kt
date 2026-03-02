package cz.pef.mendelu.examtemplate2024.ui.screens.map_screen


import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import java.io.Serializable

sealed class MarkerClusteringScreenUIState () : Serializable {
    object Loading : MarkerClusteringScreenUIState()
    class DataLoaded(val data: MapData) : MarkerClusteringScreenUIState()
    class ClickedItem(val item: CryptoLocations, val clicked: Boolean): MarkerClusteringScreenUIState()

    class SheetDismiss(val item: CryptoLocations?, val clicked: Boolean): MarkerClusteringScreenUIState()
}