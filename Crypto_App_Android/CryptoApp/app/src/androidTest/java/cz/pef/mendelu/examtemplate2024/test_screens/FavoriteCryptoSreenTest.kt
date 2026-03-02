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
import org.junit.After
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.FixMethodOrder
import org.junit.Rule
import org.junit.Test
import org.junit.runners.MethodSorters

@HiltAndroidTest
@FixMethodOrder(MethodSorters.NAME_ASCENDING)
class FavoriteCryptoSreenTest {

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
    fun c_favorite_list_display_test() {
        launchFavoriteCryptoScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("favorite_crypto_list").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("favorite_crypto_list").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun d_crypto_item_content_test() {
        launchFavoriteCryptoScreenWithNavigation()

        with(composeRule) {

            waitForIdle()
           
            onNodeWithTag("crypto_card_bitcoin").assertExists()

            onNodeWithTag("crypto_name_bitcoin").assertExists()

            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @Test
    fun e_crypto_item_click_navigation_test() {
        launchFavoriteCryptoScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("favorite_crypto_list").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("crypto_card_bitcoin").performClick()
            waitForIdle()

            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.DetailCryptoScreen.route)
            Thread.sleep(1000)
        }
    }

    @Test
    fun f_bottom_navigation_test() {
        launchFavoriteCryptoScreenWithNavigation()

        with(composeRule) {
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("bottom_navigation_bar").fetchSemanticsNodes().isNotEmpty()
            }

            onNodeWithTag("bottom_navigation_bar").assertExists()
            onNodeWithTag("bottom_navigation_bar").assertIsDisplayed()
            waitForIdle()
            Thread.sleep(1000)
        }
    }

    @OptIn(ExperimentalFoundationApi::class)
    private fun launchFavoriteCryptoScreenWithNavigation() {
        composeRule.activity.setContent {
            MaterialTheme {
                navController = rememberNavController()
                NavGraph(
                    navController = navController as NavHostController,
                    navigation = TestNavigationRouter(navController as NavHostController),
                    startDestination = Destination.FavoriteCryptoScreen.route
                )
            }
        }
    }
}
