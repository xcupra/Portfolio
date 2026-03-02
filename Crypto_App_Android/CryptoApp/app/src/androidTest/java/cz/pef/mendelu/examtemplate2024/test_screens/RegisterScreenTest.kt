package cz.pef.mendelu.examtemplate2024.test_screens

import cz.pef.mendelu.examtemplate2024.Test.TestNavigationRouter

import androidx.activity.compose.setContent
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.navigation.NavController
import androidx.navigation.NavHostController
import androidx.navigation.compose.rememberNavController
import cz.pef.mendelu.examtemplate2024.MainActivity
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
class UITestRegisterScreen {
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
    fun a_name_empty_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("name_input").assertIsDisplayed()
            onNodeWithTag("email_input").assertIsDisplayed()
            onNodeWithTag("password_input").assertIsDisplayed()
            onNodeWithTag("confirm_password_input").assertIsDisplayed()

            onNodeWithTag("email_input").performTextInput("test@email.com")
            onNodeWithTag("password_input").performTextInput("password123")
            onNodeWithTag("confirm_password_input").performTextInput("password123")

            onNodeWithTag("register_button").performClick()
            waitForIdle()

            onNodeWithTag("error_message").assertIsDisplayed()
            Thread.sleep(1000)
        }
    }

    @Test
    fun b_email_incorrect_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("name_input").assertIsDisplayed()
            onNodeWithTag("name_input").performTextInput("Test User")
            onNodeWithTag("email_input").performTextInput("invalidmail")
            onNodeWithTag("password_input").performTextInput("password123")
            onNodeWithTag("confirm_password_input").performTextInput("password123")

            onNodeWithTag("register_button").performClick()
            waitForIdle()

            onNodeWithTag("error_message").assertIsDisplayed()
            Thread.sleep(1000)
        }
    }

    @Test
    fun c_password_too_short_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("name_input").performTextInput("Test User")
            onNodeWithTag("email_input").performTextInput("test@email.com")
            onNodeWithTag("password_input").performTextInput("pass")
            onNodeWithTag("confirm_password_input").performTextInput("pass")

            onNodeWithTag("register_button").performClick()
            waitForIdle()

            onNodeWithTag("error_message").assertIsDisplayed()
            Thread.sleep(1000)
        }
    }

    @Test
    fun d_passwords_do_not_match_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("name_input").performTextInput("Test User")
            onNodeWithTag("email_input").performTextInput("test@email.com")
            onNodeWithTag("password_input").performTextInput("password123")
            onNodeWithTag("confirm_password_input").performTextInput("password456")

            onNodeWithTag("register_button").performClick()
            waitForIdle()

            onNodeWithTag("error_message").assertIsDisplayed()
            Thread.sleep(1000)
        }
    }

    @Test
    fun e_successful_registration_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("name_input").performTextInput("Test User")
            onNodeWithTag("email_input").performTextInput("test@email.com")
            onNodeWithTag("password_input").performTextInput("password123")
            onNodeWithTag("confirm_password_input").performTextInput("password123")

            onNodeWithTag("register_button").performClick()
            waitForIdle()
            Thread.sleep(1000)

            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.CryptoMainScreen.route)
        }
    }

    @Test
    fun f_navigate_to_login_screen_Test() {
        launchRegisterScreenWithNavigation()

        with(composeRule) {
            onNodeWithTag("login_link").performClick()
            waitForIdle()

            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.LoginScreen.route)
            Thread.sleep(1000)
        }
    }

    @OptIn(ExperimentalFoundationApi::class)
    private fun launchRegisterScreenWithNavigation() {
        composeRule.activity.setContent {
            MaterialTheme {
                navController = rememberNavController()
                NavGraph(
                    navController = navController as NavHostController,
                    navigation = TestNavigationRouter(navController as NavHostController),
                    startDestination = Destination.RegisterScreen.route
                )
            }
        }
    }
}
