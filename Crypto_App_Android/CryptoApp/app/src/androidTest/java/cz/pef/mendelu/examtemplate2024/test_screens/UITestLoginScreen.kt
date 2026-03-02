package cz.pef.mendelu.examtemplate2024.test_screens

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
import cz.pef.mendelu.examtemplate2024.Test.TestNavigationRouter
import cz.pef.mendelu.examtemplate2024.navigation.Destination
import cz.pef.mendelu.examtemplate2024.navigation.NavGraph

import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.TestTagLoginButton
import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.TestTagLoginInputEmail
import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.TestTagLoginInputEmailError
import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.TestTagLoginInputPassword
import cz.pef.mendelu.examtemplate2024.ui.screens.login_screen.TestTagNavigationToRegister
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
class UITestLoginScree {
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
    fun a_email_incorrect_Test(){
        launchLoginScreenWithNavigation()

        with(composeRule){
            onNodeWithTag(TestTagLoginInputEmail).assertIsDisplayed()
            onNodeWithTag(TestTagLoginInputPassword).assertIsDisplayed()

            onNodeWithTag(TestTagLoginInputEmail).performTextInput("invalidmail")
            onNodeWithTag(TestTagLoginInputPassword).performTextInput("heslo123")

            onNodeWithTag(TestTagLoginButton).performClick()
            waitForIdle()

            onNodeWithTag(TestTagLoginInputEmailError).assertIsDisplayed()


        }

    }
    @Test
    fun b_password_incorrect_Test(){
        launchLoginScreenWithNavigation()

        with(composeRule){
            onNodeWithTag(TestTagLoginInputEmail).assertIsDisplayed()
            onNodeWithTag(TestTagLoginInputPassword).assertIsDisplayed()

            onNodeWithTag(TestTagLoginInputEmail).performTextInput("niekto@email.com")
            onNodeWithTag(TestTagLoginInputPassword).performTextInput("hes")

            onNodeWithTag(TestTagLoginButton).performClick()
            waitForIdle()

            onNodeWithTag(TestTagLoginInputEmailError).assertIsDisplayed()
            Thread.sleep(1000)

        }

    }

    @OptIn(ExperimentalFoundationApi::class)
    @Test
    fun c_navigate_to_main_screen_Test() {
        launchLoginScreenWithNavigation()

        with(composeRule) {

            onNodeWithTag(TestTagLoginInputEmail).assertIsDisplayed()
            onNodeWithTag(TestTagLoginInputPassword).assertIsDisplayed()

            onNodeWithTag(TestTagLoginInputEmail).performTextInput("niekto@email.com")
            onNodeWithTag(TestTagLoginInputPassword).performTextInput("heslo123")

            onNodeWithTag(TestTagLoginButton).performClick()
            waitForIdle()
            Thread.sleep(1000)

            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.CryptoMainScreen.route)
        }
    }

    @Test
    fun e_navigate_to_register_screen_Test() {
        launchLoginScreenWithNavigation()

        with(composeRule){

            onNodeWithTag(TestTagNavigationToRegister).performClick()
            waitForIdle()
            val route = navController.currentBackStackEntry?.destination?.route
            assertTrue(route == Destination.RegisterScreen.route)
            Thread.sleep(1000)
        }
    }


    @OptIn(ExperimentalFoundationApi::class)
    private fun launchLoginScreenWithNavigation() {
        composeRule.activity.setContent {
            MaterialTheme {
                navController = rememberNavController()
                NavGraph(
                    navController = navController as NavHostController,
                    navigation = TestNavigationRouter(navController as NavHostController),
                    startDestination = Destination.LoginScreen.route
                )
            }
        }
    }
}