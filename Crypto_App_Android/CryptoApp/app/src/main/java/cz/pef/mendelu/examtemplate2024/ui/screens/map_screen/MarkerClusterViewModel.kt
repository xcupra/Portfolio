package cz.pef.mendelu.examtemplate2024.ui.screens.map_screen

import android.util.Log
import android.view.View
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.mutableStateOf
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import cz.pef.mendelu.examtemplate2024.connection.CommunicationResult
import cz.pef.mendelu.examtemplate2024.connection.CryptoLocations
import cz.pef.mendelu.examtemplate2024.connection.ICurrencyRemoteRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import javax.inject.Inject
import kotlin.random.Random

@HiltViewModel
class MarkerClusterViewModel @Inject constructor(val repository: ICurrencyRemoteRepository) : ViewModel(), MarkerClusteringScreenActions{

    private val _uiState: MutableStateFlow<MarkerClusteringScreenUIState> = MutableStateFlow(value = MarkerClusteringScreenUIState.Loading)
    val uiState: StateFlow<MarkerClusteringScreenUIState> get() = _uiState.asStateFlow()

    var cryptoPlaces = mutableListOf<CryptoLocations?>(null)

    init {
        viewModelScope.launch {
            val resp = withContext(Dispatchers.IO){
                repository.getAllLocations()
            }
            when(resp){
                is CommunicationResult.ConnectionError -> {}
                is CommunicationResult.Error -> {}
                is CommunicationResult.Exception -> {}
                is CommunicationResult.Success -> {
                    Log.d("locaitons", resp.data.toString())
                    cryptoPlaces = resp.data.toMutableList()
                }
            }
            if(cryptoPlaces.isNotEmpty()){
                _uiState.update {
                    MarkerClusteringScreenUIState.DataLoaded(
                        MapData(
                            addItemsAndRecluster = true,
                            cryptoLocations = cryptoPlaces.toList()
                        ))

                }
            }
        }
    }

    fun clickedItem(item: CryptoLocations): Boolean{
        Log.d("cliceked", "true")
        _uiState.update {
            MarkerClusteringScreenUIState.ClickedItem(item, true)
        }
        return true
    }

    fun dismiss(){
        _uiState.update {
            MarkerClusteringScreenUIState.SheetDismiss(null,false)
        }
    }

    override fun generateNewMarkers() {

    }

    override fun hideMarkers() {

    }

    override fun showMarkers() {

    }

}