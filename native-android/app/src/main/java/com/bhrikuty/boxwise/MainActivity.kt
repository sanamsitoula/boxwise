package com.bhrikuty.boxwise

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.bhrikuty.boxwise.theme.BoxWiseTheme
import com.bhrikuty.boxwise.ui.screens.AddBoxScreen
import com.bhrikuty.boxwise.ui.screens.BoxDetailScreen
import com.bhrikuty.boxwise.ui.screens.ChecklistScreen
import com.bhrikuty.boxwise.ui.screens.MoveDayScreen
import com.bhrikuty.boxwise.ui.screens.MoveDetailScreen
import com.bhrikuty.boxwise.ui.screens.MoveListScreen
import com.bhrikuty.boxwise.ui.screens.RoomBrowserScreen
import com.bhrikuty.boxwise.ui.screens.SearchScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            BoxWiseTheme {
                BoxWiseRoot()
            }
        }
    }
}

@Composable
fun BoxWiseRoot() {
    val navController = rememberNavController()
    NavHost(
        navController = navController,
        startDestination = "moves",
        modifier = Modifier.safeDrawingPadding()
    ) {
        composable("moves") {
            MoveListScreen(onOpenMove = { moveId -> navController.navigate("move/$moveId") })
        }
        composable(
            route = "move/{moveId}",
            arguments = listOf(navArgument("moveId") { type = NavType.StringType })
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            MoveDetailScreen(
                moveId = moveId,
                onBack = { navController.popBackStack() },
                onOpenSearch = { navController.navigate("move/$moveId/search") },
                onOpenMoveDay = { navController.navigate("move/$moveId/moveday") },
                onOpenChecklist = { navController.navigate("move/$moveId/checklist") },
                onOpenRoom = { roomId -> navController.navigate("move/$moveId/room/$roomId") },
                onAddBox = { navController.navigate("move/$moveId/addbox") }
            )
        }
        composable(
            route = "move/{moveId}/room/{roomId}",
            arguments = listOf(
                navArgument("moveId") { type = NavType.StringType },
                navArgument("roomId") { type = NavType.StringType }
            )
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            val roomId = entry.arguments?.getString("roomId").orEmpty()
            RoomBrowserScreen(
                moveId = moveId,
                roomId = roomId,
                onBack = { navController.popBackStack() },
                onAddBox = { navController.navigate("move/$moveId/addbox?roomId=$roomId") },
                onOpenBox = { boxId -> navController.navigate("move/$moveId/box/$boxId") }
            )
        }
        composable(
            route = "move/{moveId}/addbox?roomId={roomId}",
            arguments = listOf(
                navArgument("moveId") { type = NavType.StringType },
                navArgument("roomId") { type = NavType.StringType; nullable = true; defaultValue = null }
            )
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            val roomId = entry.arguments?.getString("roomId")
            AddBoxScreen(
                moveId = moveId,
                initialRoomId = roomId,
                onBack = { navController.popBackStack() },
                onSaved = { savedRoomId ->
                    navController.popBackStack()
                    navController.navigate("move/$moveId/room/$savedRoomId") {
                        launchSingleTop = true
                    }
                }
            )
        }
        composable(
            route = "move/{moveId}/box/{boxId}",
            arguments = listOf(
                navArgument("moveId") { type = NavType.StringType },
                navArgument("boxId") { type = NavType.StringType }
            )
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            val boxId = entry.arguments?.getString("boxId").orEmpty()
            BoxDetailScreen(
                moveId = moveId,
                boxId = boxId,
                onBack = { navController.popBackStack() }
            )
        }
        composable(
            route = "move/{moveId}/search",
            arguments = listOf(navArgument("moveId") { type = NavType.StringType })
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            SearchScreen(
                moveId = moveId,
                onBack = { navController.popBackStack() },
                onOpenBox = { boxId -> navController.navigate("move/$moveId/box/$boxId") }
            )
        }
        composable(
            route = "move/{moveId}/moveday",
            arguments = listOf(navArgument("moveId") { type = NavType.StringType })
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            MoveDayScreen(
                moveId = moveId,
                onBack = { navController.popBackStack() },
                onOpenBox = { boxId -> navController.navigate("move/$moveId/box/$boxId") }
            )
        }
        composable(
            route = "move/{moveId}/checklist",
            arguments = listOf(navArgument("moveId") { type = NavType.StringType })
        ) { entry ->
            val moveId = entry.arguments?.getString("moveId").orEmpty()
            ChecklistScreen(moveId = moveId, onBack = { navController.popBackStack() })
        }
    }
}
