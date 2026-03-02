package cz.pef.mendelu.examtemplate2024.test_screens

import androidx.activity.compose.setContent
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.navigation.NavController
import androidx.navigation.NavHostController
import androidx.navigation.compose.rememberNavController
import cz.pef.mendelu.examtemplate2024.MainActivity
import cz.pef.mendelu.examtemplate2024.Test.TestNavigationRouter
import cz.pef.mendelu.examtemplate2024.navigation.Destination
import cz.pef.mendelu.examtemplate2024.navigation.NavGraph
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import junit.framework.TestCase.assertTrue
import org.junit.After
import org.junit.Before
import org.junit.FixMethodOrder
import org.junit.Rule
import org.junit.Test
import org.junit.runners.MethodSorters

@HiltAndroidTest
@FixMethodOrder(MethodSorters.NAME_ASCENDING)
class UIFavoriteCryptoScreenTest {
    private lateinit var navController: NavController


    @get:Rule(order = 0)
    val hiltRule = HiltAndroidRule(this)

    @get:Rule(order = 1)
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Before
    fun setUp() {
        hiltRule.inject()
    }

    @After
    fun tearDown() {
        composeRule.activityRule.scenario.close()
    }


    @Test
    fun c_price_card_content_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("price_card").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("price_card").assertIsDisplayed()
            onNodeWithTag("price_card_content").assertIsDisplayed()
            onNodeWithTag("price_card_title").assertIsDisplayed()
            onNodeWithTag("current_price").assertIsDisplayed()
            onNodeWithTag("price_change").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun d_market_data_card_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("market_data_card").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("market_data_card").assertIsDisplayed()
            onNodeWithTag("market_data_content").assertIsDisplayed()
            onNodeWithTag("market_data_title").assertIsDisplayed()
            onNodeWithTag("market_data_stats").assertIsDisplayed()
            onNodeWithTag("market_cap").assertIsDisplayed()
            onNodeWithTag("market_rank").assertIsDisplayed()
            onNodeWithTag("high_24h").assertIsDisplayed()
            onNodeWithTag("low_24h").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun e_supply_card_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("supply_card").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("supply_card").assertIsDisplayed()
            onNodeWithTag("supply_content").assertIsDisplayed()
            onNodeWithTag("supply_title").assertIsDisplayed()
            onNodeWithTag("supply_stats").assertIsDisplayed()
            onNodeWithTag("circulating_supply").assertIsDisplayed()
            onNodeWithTag("total_supply").assertIsDisplayed()
            onNodeWithTag("max_supply").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun f_graph_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("graph_container").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("graph_card").assertIsDisplayed()
            onNodeWithTag("graph_outer_container").assertIsDisplayed()
            onNodeWithTag("price_graph").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun g_favorite_button_interaction_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("favorite_button").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("favorite_button").assertIsDisplayed()
            onNodeWithTag("favorite_button").performClick()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun h_horizontal_scroll_test() {
        launchDetailScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("info_cards").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("price_card").assertIsDisplayed()

            onNodeWithTag("info_cards").performScrollToNode(
                hasTestTag("market_data_card")
            )
            onNodeWithTag("market_data_card").assertIsDisplayed()

            onNodeWithTag("info_cards").performScrollToNode(
                hasTestTag("supply_card")
            )
            onNodeWithTag("supply_card").assertIsDisplayed()

            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @OptIn(ExperimentalFoundationApi::class)
    private fun launchDetailScreenWithNavigation() {
        composeRule.activity.setContent {
            MaterialTheme {
                navController = rememberNavController()
                NavGraph(
                    navController = navController as NavHostController,
                    navigation = TestNavigationRouter(navController as NavHostController),
                    startDestination = Destination.DetailCryptoScreen.route
                )
            }
        }
    }


}
