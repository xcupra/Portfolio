package cz.pef.mendelu.examtemplate2024.ui.screens.detail_currency

import android.content.res.Resources
import android.graphics.Paint
import android.util.DisplayMetrics
import androidx.compose.foundation.layout.Column
import cz.pef.mendelu.examtemplate2024.connection.CryptoCurrencyResult
import android.util.Log
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowForward
import androidx.compose.material.icons.filled.Home
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ElevatedCard
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.elements.BaseScreen
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.PaintingStyle.Companion.Stroke
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.nativeCanvas
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage

import cz.pef.mendelu.examtemplate2024.R
import cz.pef.mendelu.examtemplate2024.R.string.loading

import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import kotlin.time.Duration
import kotlin.time.toKotlinDuration


@Composable
fun DetailCryptoScreen(
    navigation: INavigationRouter,
) {
    var viewModel = hiltViewModel<DetailViewModel>()
    val uiState = viewModel.uiState.collectAsState()
    var cryptoCurrency by remember { mutableStateOf<CryptoCurrencyResult?>(null) }
    var historical by remember { mutableStateOf<List<Pair<Long, Double>>?>(null) }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .testTag("detail_screen_container")
    ) {
        when(uiState.value) {
            is DetailScreenCryptoUI.Loading -> {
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
            is DetailScreenCryptoUI.Success -> {
                cryptoCurrency = (uiState.value as DetailScreenCryptoUI.Success).crypto
                historical = (uiState.value as DetailScreenCryptoUI.Success).historical

                val width = Resources.getSystem().displayMetrics.densityDpi * 0.83

                BaseScreen(
                    onBackClick = { navigation.navigateToListCryptoScreen() },
                    modifier = Modifier.testTag("base_screen")
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(paddingValues = it)
                            .testTag("detail_content")
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .testTag("header_row"),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            AsyncImage(
                                model = cryptoCurrency?.image,
                                contentDescription = "Crypto icon",
                                modifier = Modifier
                                    .size(64.dp)
                                    .clip(CircleShape)
                                    .testTag("crypto_image")
                            )
                            Spacer(modifier = Modifier.width(16.dp))
                            Column(
                                modifier = Modifier.testTag("crypto_info")
                            ) {
                                Text(
                                    text = cryptoCurrency?.name ?: "",
                                    style = MaterialTheme.typography.headlineMedium,
                                    color = Color.White,
                                    modifier = Modifier.testTag("crypto_name")
                                )
                                Text(
                                    text = cryptoCurrency?.symbol?.uppercase() ?: "",
                                    style = MaterialTheme.typography.titleMedium,
                                    color = Color.White.copy(alpha = 0.7f),
                                    modifier = Modifier.testTag("crypto_symbol")
                                )
                            }
                            Spacer(modifier = Modifier.width(32.dp))
                            IconButton(
                                onClick = { viewModel.toggleFavorite() },
                                modifier = Modifier.testTag("favorite_button")
                            ) {
                                Image(
                                    painter = painterResource(id = R.drawable.heart),
                                    contentDescription = "Favorite",
                                    modifier = Modifier.size(32.dp),
                                    colorFilter = ColorFilter.tint(
                                        color = if (viewModel.isFavorite.value) Color.Red else Color.White,
                                        blendMode = if (viewModel.isFavorite.value) BlendMode.SrcAtop else BlendMode.SrcIn
                                    )
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(24.dp))

                        LazyRow(
                            modifier = Modifier
                                .fillMaxWidth()
                                .testTag("info_cards"),
                            horizontalArrangement = Arrangement.spacedBy(16.dp)
                        ) {
                            val darkBlue = Color(0xFF0D47A1).copy(alpha = 0.85f)

                            item {
                                ElevatedCard(
                                    modifier = Modifier
                                        .width(width.dp)
                                        .height(200.dp)
                                        .testTag("price_card"),
                                    colors = CardDefaults.elevatedCardColors(
                                        containerColor = darkBlue
                                    )
                                ) {
                                    Column(
                                        modifier = Modifier
                                            .padding(16.dp)
                                            .fillMaxSize()
                                            .testTag("price_card_content"),
                                        verticalArrangement = Arrangement.SpaceBetween
                                    ) {
                                        Text(
                                            text = stringResource(id = R.string.Price_Information),
                                            style = MaterialTheme.typography.titleLarge,
                                            color = Color.White,
                                            fontWeight = FontWeight.Bold,
                                            modifier = Modifier.testTag("price_card_title")
                                        )
                                        Column {
                                            Text(
                                                text = "$${cryptoCurrency?.current_price}",
                                                style = MaterialTheme.typography.headlineMedium,
                                                color = Color.White,
                                                modifier = Modifier.testTag("current_price")
                                            )
                                            Text(
                                                text = stringResource(id = R.string.Change)+": ${cryptoCurrency?.price_change_percentage_24h}%",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = if ((cryptoCurrency?.price_change_percentage_24h ?: 0.0) >= 0)
                                                    Color.Green else Color.Red,
                                                fontWeight = FontWeight.Bold,
                                                modifier = Modifier.testTag("price_change")
                                            )
                                        }
                                    }
                                }
                            }

                            item {
                                ElevatedCard(
                                    modifier = Modifier
                                        .width(width.dp)
                                        .height(200.dp)
                                        .testTag("market_data_card"),
                                    colors = CardDefaults.elevatedCardColors(
                                        containerColor = darkBlue
                                    )
                                ) {
                                    Column(
                                        modifier = Modifier
                                            .padding(16.dp)
                                            .fillMaxSize()
                                            .testTag("market_data_content")
                                    ) {
                                        Text(
                                            text = stringResource(id = R.string.Market_Data),
                                            style = MaterialTheme.typography.titleLarge,
                                            color = Color.White,
                                            fontWeight = FontWeight.Bold,
                                            modifier = Modifier.testTag("market_data_title")
                                        )
                                        Spacer(modifier = Modifier.height(8.dp))
                                        Column(
                                            verticalArrangement = Arrangement.spacedBy(4.dp),
                                            modifier = Modifier.testTag("market_data_stats")
                                        ) {
                                            Text(
                                                stringResource(id = R.string.Market_Cap)+": $${cryptoCurrency?.market_cap}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("market_cap")
                                            )
                                            Text(
                                                stringResource(id = R.string.Rank)+": #${cryptoCurrency?.market_cap_rank}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("market_rank")
                                            )
                                            Text(
                                                stringResource(id = R.string.high)+": $${cryptoCurrency?.high_24h}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("high_24h")
                                            )
                                            Text(
                                                stringResource(id = R.string.Low)+": $${cryptoCurrency?.low_24h}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("low_24h")
                                            )
                                        }
                                    }
                                }
                            }

                            item {
                                ElevatedCard(
                                    modifier = Modifier
                                        .width(width.dp)
                                        .height(200.dp)
                                        .testTag("supply_card"),
                                    colors = CardDefaults.elevatedCardColors(
                                        containerColor = darkBlue
                                    )
                                ) {
                                    Column(
                                        modifier = Modifier
                                            .padding(16.dp)
                                            .fillMaxSize()
                                            .testTag("supply_content")
                                    ) {
                                        Text(
                                            text = stringResource(id = R.string.Supply_Information),
                                            style = MaterialTheme.typography.titleLarge,
                                            color = Color.White,
                                            fontWeight = FontWeight.Bold,
                                            modifier = Modifier.testTag("supply_title")
                                        )
                                        Spacer(modifier = Modifier.height(8.dp))
                                        Column(
                                            verticalArrangement = Arrangement.spacedBy(4.dp),
                                            modifier = Modifier.testTag("supply_stats")
                                        ) {
                                            Text(
                                                stringResource(id = R.string.circulating)+": ${cryptoCurrency?.circulating_supply}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("circulating_supply")
                                            )
                                            Text(
                                                stringResource(id = R.string.total)+": ${cryptoCurrency?.total_supply}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("total_supply")
                                            )
                                            Text(
                                                "Max: ${cryptoCurrency?.max_supply}",
                                                style = MaterialTheme.typography.bodyLarge,
                                                color = Color.White,
                                                modifier = Modifier.testTag("max_supply")
                                            )
                                        }
                                    }
                                }
                            }
                        }

                        if (historical != null) {
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .weight(1f)
                                    .testTag("graph_container")
                            ) {
                                CryptoPriceGraph(
                                    prices = historical!!,
                                    modifier = Modifier.testTag("price_graph")
                                )
                            }
                        }
                    }
                }
            }
            is DetailScreenCryptoUI.Error -> {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .testTag("error_container"),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = stringResource(id = R.string.Error_loading_data),
                        color = Color.Red,
                        modifier = Modifier.testTag("error_message")
                    )
                }
            }
        }
    }
}

@Composable
fun CryptoPriceGraph(
    prices: List<Pair<Long, Double>>,
    modifier: Modifier
) {
    val dataPoints = prices.map { (timestamp, price) ->
        val date = LocalDateTime.ofInstant(Instant.ofEpochMilli(timestamp), ZoneId.systemDefault())
        date to price
    }

    val minPrice = dataPoints.minOf { it.second }
    val maxPrice = dataPoints.maxOf { it.second }
    val minDate = dataPoints.first().first
    val maxDate = dataPoints.last().first

    Card(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
            .testTag("graph_card"),
        shape = RoundedCornerShape(8.dp),
        elevation = CardDefaults.cardElevation(8.dp)
    ) {
        Column(modifier = Modifier.testTag("graph_outer_container")) {
            Canvas(modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
                .testTag("price_graph")
            ) {
                val width = size.width
                val height = size.height

                // Adjust padding for larger spacing
                val padding = 100.dp.toPx()

                fun normalizeX(date: LocalDateTime): Float {
                    val totalDuration = maxDate.toEpochSecond(ZoneId.systemDefault().rules.getOffset(maxDate)) -
                            minDate.toEpochSecond(ZoneId.systemDefault().rules.getOffset(minDate))
                    val currentDuration = date.toEpochSecond(ZoneId.systemDefault().rules.getOffset(date)) -
                            minDate.toEpochSecond(ZoneId.systemDefault().rules.getOffset(minDate))
                    return (currentDuration.toFloat() / totalDuration) * (width - 2 * padding) + padding
                }

                fun normalizeY(price: Double): Float {
                    return height - ((price - minPrice) / (maxPrice - minPrice)).toFloat() * (height - 2 * padding) - padding
                }

                val path = Path()
                if (dataPoints.isNotEmpty()) {
                    path.moveTo(
                        normalizeX(dataPoints[0].first),
                        normalizeY(dataPoints[0].second)
                    )

                    for (i in 1 until dataPoints.size) {
                        val prevX = normalizeX(dataPoints[i - 1].first)
                        val prevY = normalizeY(dataPoints[i - 1].second)
                        val currentX = normalizeX(dataPoints[i].first)
                        val currentY = normalizeY(dataPoints[i].second)

                        val midX = (prevX + currentX) / 2

                        path.quadraticBezierTo(
                            prevX, prevY,
                            midX, (prevY + currentY) / 2
                        )
                    }

                    path.lineTo(
                        normalizeX(dataPoints.last().first),
                        normalizeY(dataPoints.last().second)
                    )
                }

                // Draw the graph line in purple color
                drawPath(
                    path = path,
                    color = Color(0xFF9C27B0), // Purple color for the graph line
                    style = Stroke(width = 3.dp.toPx())
                )

                // Draw y-axis labels (prices) on the left side of the graph in purple color
                val stepCount = 5 // Number of steps for y-axis labels
                for (i in 0..stepCount) {
                    val priceStep = minPrice + i * (maxPrice - minPrice) / stepCount
                    val yPosition = normalizeY(priceStep)

                    drawContext.canvas.nativeCanvas.save()
                    drawContext.canvas.nativeCanvas.rotate(-45f, padding / 2, yPosition)
                    drawContext.canvas.nativeCanvas.drawText(
                        "%.2f".format(priceStep),
                        padding / 2,
                        yPosition,
                        android.graphics.Paint().apply {
                            color = android.graphics.Color.parseColor("#9C27B0") // Purple color for y-axis labels
                            textSize = 20f // Adjust size as needed
                            textAlign = android.graphics.Paint.Align.LEFT // Align text to the left edge
                        }
                    )
                    drawContext.canvas.nativeCanvas.restore()
                }

                // Draw x-axis labels (dates) with format dd.MM.yyyy and rotated slanted in purple color
                dataPoints.forEachIndexed { index, (date, _) ->
                    if (index % 30 == 0) { // Adjust interval as needed to avoid cluttering
                        drawContext.canvas.nativeCanvas.save()
                        drawContext.canvas.nativeCanvas.rotate(-45f, normalizeX(date), height - padding / 3)
                        drawContext.canvas.nativeCanvas.drawText(
                            date.format(DateTimeFormatter.ofPattern("dd.MM.yyyy")),
                            normalizeX(date),
                            height - padding / 3,
                            android.graphics.Paint().apply {
                                color = android.graphics.Color.parseColor("#9C27B0") // Purple color for x-axis labels
                                textSize = 20f // Adjust size as needed
                                textAlign = android.graphics.Paint.Align.CENTER // Center-align x-axis labels
                            }
                        )
                        drawContext.canvas.nativeCanvas.restore()
                    }
                }

                // Add "Price" label above the x-axis in purple color
                drawContext.canvas.nativeCanvas.drawText(
                    "Date",
                    width / 2,
                    height - padding / 1.5f,
                    android.graphics.Paint().apply {
                        color = android.graphics.Color.parseColor("#9C27B0") // Purple color for x-axis label
                        textSize = 24f // Adjust size as needed
                        textAlign = android.graphics.Paint.Align.CENTER // Center-align x-axis label
                    }
                )

                // Add "Date" label at the start of the y-axis in purple color
                drawContext.canvas.nativeCanvas.save()
                drawContext.canvas.nativeCanvas.rotate(-90f, padding / 4, height / 2)
                drawContext.canvas.nativeCanvas.drawText(
                    "Price in $",
                    padding / 4,
                    height / 2,
                    android.graphics.Paint().apply {
                        color = android.graphics.Color.parseColor("#9C27B0") // Purple color for y-axis label
                        textSize = 24f // Adjust size as needed
                        textAlign = android.graphics.Paint.Align.CENTER // Center-align y-axis label vertically
                    }
                )
                drawContext.canvas.nativeCanvas.restore()
            }
        }
    }
}





