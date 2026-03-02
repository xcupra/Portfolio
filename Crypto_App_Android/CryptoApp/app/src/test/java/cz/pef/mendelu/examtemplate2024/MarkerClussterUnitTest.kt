package cz.pef.mendelu.examtemplate2024


import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ViewModelTest {

    private val viewModel = ViewModel()

    @Test
    fun testClickedItem() {
        // Arrange
        val testItem = CryptoLocations(1, "Test Location")

        // Act
        val result = viewModel.clickedItem(testItem)

        // Assert that the function returns true
        assertTrue(result)

        // Assert that the UI state is updated correctly
        val uiState = viewModel.uiState.value
        assertTrue(uiState is MarkerClusteringScreenUIStateTest.ClickedItem)
        if (uiState is MarkerClusteringScreenUIStateTest.ClickedItem) {
            assertEquals(testItem, uiState.item)
            assertTrue(uiState.clicked)
        }
    }

    @Test
    fun testDismiss() {
        // Act
        viewModel.dismiss()

        // Assert that the UI state is updated correctly
        val uiState = viewModel.uiState.value
        assertTrue(uiState is MarkerClusteringScreenUIStateTest.SheetDismiss)
        if (uiState is MarkerClusteringScreenUIStateTest.SheetDismiss) {
            assertNull(uiState.item)
            assertFalse(uiState.dismissed)
        }
    }
}

sealed class MarkerClusteringScreenUIStateTest {
    data class ClickedItem(val item: CryptoLocations?, val clicked: Boolean) : MarkerClusteringScreenUIStateTest()
    data class SheetDismiss(val item: CryptoLocations?, val dismissed: Boolean) : MarkerClusteringScreenUIStateTest()
}


data class CryptoLocations(val id: Int, val name: String)


class ViewModel {
    private val _uiState = MutableStateFlow<MarkerClusteringScreenUIStateTest>(
        MarkerClusteringScreenUIStateTest.SheetDismiss(null, false)
    )
    val uiState: StateFlow<MarkerClusteringScreenUIStateTest> = _uiState

    fun clickedItem(item: CryptoLocations): Boolean {
        _uiState.value = MarkerClusteringScreenUIStateTest.ClickedItem(item, true)
        return true
    }

    fun dismiss() {
        _uiState.value = MarkerClusteringScreenUIStateTest.SheetDismiss(null, false)
    }
}




