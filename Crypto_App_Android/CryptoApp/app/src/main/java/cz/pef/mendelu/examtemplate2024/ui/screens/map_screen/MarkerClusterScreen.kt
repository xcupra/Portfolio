package cz.pef.mendelu.examtemplate2024.ui.screens.map_screen

import android.util.Log
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.google.android.gms.maps.GoogleMap
import com.google.android.gms.maps.model.CameraPosition
import com.google.android.gms.maps.model.LatLng
import com.google.maps.android.clustering.ClusterManager
import com.google.maps.android.clustering.algo.GridBasedAlgorithm
import com.google.maps.android.compose.GoogleMap
import com.google.maps.android.compose.MapEffect
import com.google.maps.android.compose.MapUiSettings
import com.google.maps.android.compose.MapsComposeExperimentalApi
import com.google.maps.android.compose.rememberCameraPositionState
import cz.pef.mapapplication2024.map.CustomMapRenderer
import cz.pef.mendelu.examtemplate2024.R
import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.elements.BaseScreen
import kotlinx.coroutines.launch


@Composable
fun MarkerClusterScreen(navigation: INavigationRouter) {

    val viewModel = hiltViewModel<MarkerClusterViewModel>()

    val data = remember {
        mutableStateOf<MapData>(MapData())
    }

    val state = viewModel.uiState.collectAsStateWithLifecycle()

    var clickedItem by remember {
        mutableStateOf<CryptoLocations?>(null)
    }

    var clicked by remember {
        mutableStateOf(false)
    }

    state.value.let {
        when(it){
            is MarkerClusteringScreenUIState.DataLoaded -> {
                data.value = it.data
                Log.d("locations2", data.value.cryptoLocations.toString())
            }
            MarkerClusteringScreenUIState.Loading -> {

            }

            is MarkerClusteringScreenUIState.ClickedItem -> {
                clickedItem = it.item
                clicked = it.clicked

            }
            is MarkerClusteringScreenUIState.SheetDismiss -> {
                clickedItem = it.item
                clicked = it.clicked
            }
        }
    }

    BaseScreen(
        topBarText = stringResource(id = R.string.crypto_map),
        onBackClick = {navigation.returnBack()},
        showLoading = false,
        placeholderScreenContent = null,
    ) {
        MarkerClusterScreenContent(
            paddingValues = it,
            viewModel = viewModel,
            navigation = navigation,
            mapData = data.value,
            clickedItem = clickedItem,
            clicked = clicked
            )
    }
}

@OptIn(MapsComposeExperimentalApi::class, ExperimentalMaterial3Api::class)
@Composable
fun MarkerClusterScreenContent(
    paddingValues: PaddingValues,
    navigation: INavigationRouter,
    viewModel: MarkerClusterViewModel,
    mapData: MapData?,
    clickedItem: CryptoLocations?,
    clicked: Boolean
) {
    val mapUiSettings by remember {
        mutableStateOf(
            MapUiSettings(
                zoomControlsEnabled = false,
                mapToolbarEnabled = false
            )
        )
    }
    val cameraPositionState = rememberCameraPositionState {
        position = CameraPosition.fromLatLngZoom(LatLng(49.62352578743681, 15.346186434122867), 5f)
    }
    val context = LocalContext.current

    var googleMap by remember { mutableStateOf<GoogleMap?>(null) }
    var clusterRender by remember { mutableStateOf<CustomMapRenderer?>(null) }
    var clusterManager by remember { mutableStateOf<ClusterManager<CryptoLocations>?>(null) }

    if (mapData != null && mapData.cryptoLocations.isNotEmpty()) {
        clusterManager?.addItems(mapData.cryptoLocations)
        clusterManager?.cluster()
    }

    val sheetState = rememberModalBottomSheetState()
    val scope = rememberCoroutineScope()
    var showBottomSheet by remember { mutableStateOf(clicked) }

    Box(
        Modifier
            .fillMaxSize()
            .padding(paddingValues)
    ) {
        GoogleMap(
            modifier = Modifier.fillMaxHeight(),
            uiSettings = mapUiSettings,
            cameraPositionState = cameraPositionState
        ) {
            if (mapData != null) {

                MapEffect { map ->
                    if (googleMap == null) {
                        googleMap = map
                    }
                    if (clusterManager == null) {
                        clusterManager = ClusterManager(context, googleMap)
                        clusterRender = CustomMapRenderer(context, googleMap!!, clusterManager!!)
                        clusterManager?.apply {
                            algorithm = GridBasedAlgorithm()
                            renderer = clusterRender
                            addItems(mapData.cryptoLocations)
                            setOnClusterItemClickListener { item ->
                                viewModel.clickedItem(item)
                            }
                        }
                    }

                    googleMap?.setOnCameraIdleListener {
                        clusterManager?.cluster()
                    }
                }

                // Bottom Sheet with updated colors and coordinates
                if (clickedItem != null && clicked) {
                    ModalBottomSheet(
                        onDismissRequest = { viewModel.dismiss() },
                        sheetState = sheetState,
                        containerColor = Color(0xFF0D47A1).copy(alpha = 0.85f), // Dark blue background
                        shape = RoundedCornerShape(topStart = 16.dp, topEnd = 16.dp)
                    ) {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(24.dp),
                            verticalArrangement = Arrangement.spacedBy(16.dp)
                        ) {
                            // Place Name
                            Text(
                                text = clickedItem.name ?: "Unknown Location",
                                style = MaterialTheme.typography.headlineMedium,
                                color = Color.White // White text color
                            )

                            HorizontalDivider(color = Color.White)

                            // Coordinates Display
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Icon(
                                    imageVector = Icons.Default.LocationOn,
                                    contentDescription = null,
                                    tint = Color.White // White icon color
                                )
                                Text(
                                    text = "Lat: ${clickedItem.latitude}, Lng: ${clickedItem.longitude}",
                                    style = MaterialTheme.typography.bodyLarge,
                                    color = Color.White // White text color
                                )
                            }

                            // Type of Place
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                Text(
                                    text = "Type: ${clickedItem.type}",
                                    style = MaterialTheme.typography.bodyLarge,
                                    color = Color.White // White text color
                                )
                            }

                            // Close Button
                            Button(
                                onClick = {
                                    scope.launch { sheetState.hide() }.invokeOnCompletion {
                                        if (!sheetState.isVisible) {
                                            viewModel.dismiss()
                                        }
                                    }
                                },
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(top = 16.dp),
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = Color.White // White button background
                                )
                            ) {
                                Text("Close", color = Color.Black) // Black text for the button
                            }
                        }
                    }
                }
            }
        }
    }
}



