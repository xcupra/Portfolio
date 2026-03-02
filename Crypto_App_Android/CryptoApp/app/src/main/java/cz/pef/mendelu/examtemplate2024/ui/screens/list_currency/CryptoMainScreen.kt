package cz.pef.mendelu.examtemplate2024.ui.screens.list_currency

import android.util.Log
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowForward
import androidx.compose.material.icons.filled.Home
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarColors
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.elements.BaseScreen
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.datastore.dataStore
import coil.compose.AsyncImage
import com.google.android.material.progressindicator.CircularProgressIndicator
import cz.pef.mendelu.examtemplate2024.ui.elements.BottomBar
import cz.pef.va2_2024_petstore.ui.dataStore.StoreCrypto
import kotlinx.coroutines.delay
import java.util.Timer
import kotlin.concurrent.schedule
import kotlin.time.Duration.Companion.minutes
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import cz.pef.mendelu.examtemplate2024.R


@Composable
fun CryptoMainScreen(
    navigation: INavigationRouter
) {
    val viewModel = hiltViewModel<MainScreenViewModel>()
    val uiState = viewModel.uiState.collectAsState()
    var cryptoCurrency by remember {
        mutableStateOf<List<CryptoCurrencyResult>?>(null)
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .testTag("crypto_main_screen_container")
    ) {
        when(uiState.value) {
            is CryptoScreenUI.Loading -> {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(Color(0xFF1A1B1E))
                        .testTag("loading_container"),
                    contentAlignment = Alignment.Center
                ) {
                    Column(
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center,
                        modifier = Modifier.testTag("loading_content")
                    ) {
                        CircularProgressIndicator(
                            color = Color(0xFF6200EE),
                            modifier = Modifier
                                .size(50.dp)
                                .testTag("loading_indicator")
                        )
                        Spacer(modifier = Modifier.height(16.dp))
                        Text(
                            text = stringResource(id = R.string.loading),
                            color = Color.White,
                            style = MaterialTheme.typography.bodyLarge,
                            modifier = Modifier.testTag("loading_text")
                        )
                    }
                }
            }
            is CryptoScreenUI.Success -> {
                cryptoCurrency = (uiState.value as CryptoScreenUI.Success).currencies
                CryptoMainScreenContent(
                    navigation = navigation,
                    cryptoCurrency = cryptoCurrency,
                    viewModel = viewModel
                )
            }
            is CryptoScreenUI.CryptoUpdated -> {
                LaunchedEffect(Unit) {
                    navigation.navigateToDetailScreen()
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CryptoMainScreenContent(
    navigation: INavigationRouter,
    cryptoCurrency: List<CryptoCurrencyResult>?,
    viewModel: MainScreenViewModel
) {
    BaseScreen(
        topBarText = "Crypto",
        bottomBar1 = {
            BottomBar(
                navController = navigation.getNavController(),
                indexPicked = 0,
                modifier = Modifier.testTag("bottom_navigation_bar")
            )
        },
        modifier = Modifier.testTag("base_screen_container")
    ) { innerPadding ->
        Surface(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .testTag("crypto_surface_container"),
            color = Color(0xFF1A237E)
        ) {
            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 16.dp)
                    .testTag("crypto_list"),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                cryptoCurrency?.let { currencies ->
                    items(currencies) { currency ->
                        CryptoListItem(
                            currency = currency,
                            onItemClick = { viewModel.clickedCurrency(currency) },
                            modifier = Modifier.testTag("crypto_item_${currency.id}")
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun CryptoListItem(
    currency: CryptoCurrencyResult,
    onItemClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier
            .fillMaxWidth()
            .clickable(onClick = onItemClick)
            .testTag("crypto_card_${currency.id}"),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        colors = CardDefaults.cardColors(
            containerColor = Color(0xFF1A237E).lighter()
        )
    ) {
        Row(
            modifier = Modifier
                .padding(16.dp)
                .fillMaxWidth()
                .testTag("crypto_row_${currency.id}"),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier.testTag("crypto_info_row_${currency.id}")
            ) {
                AsyncImage(
                    model = currency.image,
                    contentDescription = "Crypto icon",
                    modifier = Modifier
                        .size(40.dp)
                        .clip(CircleShape)
                        .testTag("crypto_image_${currency.id}")
                )
                Spacer(modifier = Modifier.width(16.dp))
                Column(
                    modifier = Modifier.testTag("crypto_details_${currency.id}")
                ) {
                    Text(
                        text = currency.name ?: "",
                        style = MaterialTheme.typography.titleMedium,
                        color = Color.White,
                        modifier = Modifier.testTag("crypto_name_${currency.id}")
                    )
                    Text(
                        text = "$ ${currency.current_price?.toString() ?: "N/A"}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = getPriceColor(currency.price_change_percentage_24h),
                        modifier = Modifier.testTag("crypto_price_${currency.id}")
                    )
                }
            }
            Icon(
                imageVector = Icons.Default.ArrowForward,
                contentDescription = "View details",
                tint = Color.White,
                modifier = Modifier.testTag("crypto_arrow_${currency.id}")
            )
        }
    }
}
fun getPriceColor(priceChange: Double?): Color {
    return when {
        priceChange == null -> Color.White.copy(alpha = 0.7f)
        priceChange > 0 -> Color.Green
        priceChange < 0 -> Color.Red
        else -> Color.White.copy(alpha = 0.7f)
    }
}

fun Color.lighter(factor: Float = 0.3f): Color {
    return Color(
        red = red + (1f - red) * factor,
        green = green + (1f - green) * factor,
        blue = blue + (1f - blue) * factor,
        alpha = alpha
    )
}


@Composable
fun LoadingScreen() {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xFF1A1B1E)),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            CircularProgressIndicator(
                color = Color(0xFF6200EE),
                modifier = Modifier.size(50.dp)
            )
            Spacer(modifier = Modifier.height(16.dp))
            Text(
                text = stringResource(id = R.string.loading) ,
                color = Color.White,
                style = MaterialTheme.typography.bodyLarge
            )
        }
    }
}