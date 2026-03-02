package cz.pef.mendelu.examtemplate2024.test_screens

import androidx.activity.compose.setContent
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.navigation.NavController
import androidx.navigation.NavHostController
import androidx.navigation.compose.rememberNavController
import cz.pef.mendelu.examtemplate2024.navigation.Destination
import cz.pef.mendelu.examtemplate2024.navigation.NavGraph
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import org.junit.Before
import org.junit.FixMethodOrder
import org.junit.Rule
import org.junit.Test
import org.junit.runners.MethodSorters
import cz.pef.mendelu.examtemplate2024.MainActivity
import cz.pef.mendelu.examtemplate2024.Test.TestNavigationRouter
import cz.pef.mendelu.examtemplate2024.mock.ServerMock
import junit.framework.TestCase.assertTrue
import org.junit.After

@HiltAndroidTest
@FixMethodOrder(MethodSorters.NAME_ASCENDING)
class UICryptoMainScreenTest {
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
    fun a_loading_screen_test() {
        launchCryptoMainScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("loading_screen").assertIsDisplayed()
            onNodeWithTag("loading_indicator").assertIsDisplayed()
            waitForIdle()
        }
        Thread.sleep(1000)
    }

    @Test
    fun verifyExactItemCount() {
        launchCryptoMainScreenWithNavigation()
        with(composeRule) {
            // Počkáme na načítanie LazyColumn
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("crypto_list").fetchSemanticsNodes().isNotEmpty()
            }

            // Overíme presný počet položiek pre každý item
            onAllNodesWithTag("crypto_list").assertCountEquals(10)
        }
    }

    @Test
    fun c_crypto_item_click_navigation_test() {
        launchCryptoMainScreenWithNavigation()

        with(composeRule) {
            val targetCrypto = "Bitcoin"
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("crypto_list").fetchSemanticsNodes().isNotEmpty()
            }
            waitForIdle()
            Thread.sleep(1000)
            onNode(hasText(targetCrypto)).assertIsDisplayed()
            onNode(hasText(targetCrypto)).performClick()
            waitForIdle()
            Thread.sleep(1000)

            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.DetailCryptoScreen.route)
        }
    }

    @Test
    fun d_crypto_item_screen_perform_click() {
        launchCryptoMainScreenWithNavigation()

        with(composeRule) {
            val targetCrypto = "Dogecoin"
            waitUntil(timeoutMillis = 5000) {
                onAllNodesWithTag("crypto_list").fetchSemanticsNodes().isNotEmpty()
            }
            waitForIdle()
            Thread.sleep(1000)
            onNodeWithTag("crypto_list").performScrollToNode(hasText(targetCrypto))
            waitForIdle()
            Thread.sleep(1000)

        }
    }


    @OptIn(ExperimentalFoundationApi::class)
    private fun launchCryptoMainScreenWithNavigation() {
        composeRule.activity.setContent {
            MaterialTheme {
                navController = rememberNavController()
                NavGraph(
                    navController = navController as NavHostController,
                    navigation = TestNavigationRouter(navController as NavHostController),
                    startDestination = Destination.CryptoMainScreen.route
                )
            }
        }
    }
}


