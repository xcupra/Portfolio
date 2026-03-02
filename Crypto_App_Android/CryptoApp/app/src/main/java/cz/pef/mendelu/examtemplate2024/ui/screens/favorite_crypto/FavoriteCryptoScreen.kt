package cz.pef.mendelu.examtemplate2024.ui.screens.favorite_crypto

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import coil.compose.AsyncImage
import cz.pef.mendelu.examtemplate2024.R

import cz.pef.mendelu.examtemplate2024.navigation.INavigationRouter
import cz.pef.mendelu.examtemplate2024.ui.elements.BaseScreen
import cz.pef.mendelu.examtemplate2024.ui.elements.BottomBar


@Composable
fun FavoriteCryptoScreen(navigation: INavigationRouter) {
    val viewModel = hiltViewModel<FavoriteCryptoScreenViewModel>()
    val uiState = viewModel.uiState.collectAsState()

    BaseScreen(
        bottomBar1 = {
            BottomBar(
                navController = navigation.getNavController(),
                indexPicked = 1,
                modifier = Modifier.testTag("bottom_navigation_bar")
            )
        },
        modifier = Modifier.testTag("favorite_screen_container")
    ) { paddingValues ->
        when (val state = uiState.value) {
            is FavoriteCryptoUI.Loading -> {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .testTag("loading_container"),
                    contentAlignment = Alignment.Center
                ) {
                    CircularProgressIndicator(
                        modifier = Modifier.testTag("loading_indicator")
                    )
                    Text(
                        text = stringResource(id = R.string.loading),
                        color = Color.White,
                        style = MaterialTheme.typography.bodyLarge,
                        modifier = Modifier.testTag("loading_text")
                    )
                }
            }
            is FavoriteCryptoUI.Successes -> {
                if (state.crypto.isEmpty()) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .testTag("empty_state_container"),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = stringResource(id = R.string.no_fav_crypto),
                            style = MaterialTheme.typography.titleMedium,
                            modifier = Modifier.testTag("empty_state_text")
                        )
                    }
                } else {
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(paddingValues)
                            .padding(horizontal = 16.dp)
                            .testTag("favorite_crypto_list")
                    ) {
                        items(state.crypto) { crypto ->
                            Card(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(vertical = 8.dp)
                                    .clickable {
                                        crypto.id?.let { id ->
                                            viewModel.saveFavoriteCryptoId(id)
                                            navigation.navigateToFavoriteCryptoDetailScreen()
                                        }
                                    }
                                    .testTag("crypto_card_${crypto.id}"),
                                elevation = CardDefaults.cardElevation(defaultElevation = 4.dp)
                            ) {
                                Row(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .padding(16.dp)
                                        .testTag("crypto_row_${crypto.id}"),
                                    horizontalArrangement = Arrangement.spacedBy(16.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    AsyncImage(
                                        model = crypto.image,
                                        contentDescription = crypto.name,
                                        modifier = Modifier
                                            .size(40.dp)
                                            .clip(CircleShape)
                                            .testTag("crypto_image_${crypto.id}"),
                                        contentScale = ContentScale.Crop
                                    )

                                    Column(
                                        modifier = Modifier
                                            .weight(1f)
                                            .testTag("crypto_info_${crypto.id}")
                                    ) {
                                        Text(
                                            text = crypto.name ?: stringResource(id = R.string.unknown),
                                            style = MaterialTheme.typography.titleMedium,
                                            modifier = Modifier.testTag("crypto_name_${crypto.id}")
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
            is FavoriteCryptoUI.ClickedCrypto -> {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .testTag("clicked_crypto_container"),
                    contentAlignment = Alignment.Center
                ) {
                    // Empty state
                }
            }
        }
    }
}

