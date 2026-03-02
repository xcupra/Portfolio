package cz.pef.mendelu.examtemplate2024.ui.screens.map_screen

import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import cz.pef.mendelu.examtemplate2024.connection.Place


data class MapData(
    var disableReclustering: Boolean = false,
    var addItemsAndRecluster: Boolean = false,
    var cryptoLocations: List<CryptoLocations?> = mutableListOf())
