package com.bhrikuty.boxwise.ui.screens

import android.graphics.BitmapFactory
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Checklist
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.HomeWork
import androidx.compose.material.icons.filled.Inventory2
import androidx.compose.material.icons.filled.LocalShipping
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.SearchOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.bhrikuty.boxwise.BoxWiseApp
import com.bhrikuty.boxwise.data.BoxEntity
import com.bhrikuty.boxwise.data.BoxStatus
import com.bhrikuty.boxwise.data.RoomPresets
import com.bhrikuty.boxwise.services.SearchService
import com.bhrikuty.boxwise.theme.BoxColors
import kotlinx.coroutines.launch
import java.io.File
import java.text.DateFormat
import java.util.Date

@Composable
fun LocalPhotoThumb(path: String?, boxNumber: Int, modifier: Modifier = Modifier) {
    val bmp = remember(path) {
        if (!path.isNullOrBlank() && File(path).exists()) {
            BitmapFactory.decodeFile(path)?.asImageBitmap()
        } else null
    }
    if (bmp != null) {
        Image(
            bitmap = bmp,
            contentDescription = "Box $boxNumber photo",
            contentScale = ContentScale.Crop,
            modifier = modifier
        )
    } else {
        Box(
            modifier = modifier.background(BoxColors.SurfaceContainer),
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Icon(Icons.Default.Inventory2, contentDescription = null, tint = BoxColors.Teal, modifier = Modifier.size(32.dp))
                Text("#$boxNumber", fontWeight = FontWeight.Bold, color = BoxColors.Teal, fontSize = 16.sp)
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MoveListScreen(onOpenMove: (String) -> Unit) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val moves by app.repository.observeMoves().collectAsState(initial = emptyList())
    var showNewDialog by remember { mutableStateOf(false) }
    var newTitle by remember { mutableStateOf("") }

    if (showNewDialog) {
        AlertDialog(
            onDismissRequest = { showNewDialog = false },
            title = { Text("Start a new move") },
            text = {
                OutlinedTextField(
                    value = newTitle,
                    onValueChange = { newTitle = it },
                    label = { Text("Move title (e.g. Apartment -> New House)") },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
            },
            confirmButton = {
                Button(onClick = {
                    val t = newTitle.trim().ifEmpty { "My Move" }
                    showNewDialog = false
                    newTitle = ""
                    scope.launch {
                        val id = app.repository.createMove(t)
                        onOpenMove(id)
                    }
                }) { Text("Create") }
            },
            dismissButton = {
                TextButton(onClick = { showNewDialog = false }) { Text("Cancel") }
            }
        )
    }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                title = { Text("BoxWise", fontWeight = FontWeight.Bold) },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White
                )
            )
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = { showNewDialog = true },
                containerColor = BoxColors.Teal,
                contentColor = Color.White,
                icon = { Icon(Icons.Default.Add, contentDescription = null) },
                text = { Text("New move") }
            )
        }
    ) { padding ->
        if (moves.isEmpty()) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .padding(28.dp),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Icon(Icons.Default.HomeWork, contentDescription = null, tint = BoxColors.Teal, modifier = Modifier.size(64.dp))
                Spacer(Modifier.height(16.dp))
                Text("Start your first move", fontSize = 22.sp, fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(8.dp))
                Text(
                    "Photograph every box before you seal it. Search and find anything inside in seconds — 100% offline.",
                    color = BoxColors.Muted
                )
                Spacer(Modifier.height(24.dp))
                Button(
                    onClick = { showNewDialog = true },
                    modifier = Modifier.fillMaxWidth().height(52.dp),
                    shape = RoundedCornerShape(14.dp)
                ) { Text("Start a move") }
                Spacer(Modifier.height(10.dp))
                OutlinedButton(
                    onClick = {
                        scope.launch {
                            val id = app.repository.seedSampleMove()
                            onOpenMove(id)
                        }
                    },
                    modifier = Modifier.fillMaxWidth().height(48.dp),
                    shape = RoundedCornerShape(14.dp)
                ) { Text("Load sample move") }
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                items(moves, key = { it.id }) { move ->
                    Card(
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                        border = BorderStroke(1.dp, BoxColors.Hairline),
                        modifier = Modifier.fillMaxWidth().clickable { onOpenMove(move.id) }
                    ) {
                        Row(
                            modifier = Modifier.padding(16.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(44.dp)
                                    .background(BoxColors.Teal.copy(alpha = 0.12f), RoundedCornerShape(12.dp)),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(Icons.Default.Inventory2, contentDescription = null, tint = BoxColors.Teal)
                            }
                            Spacer(Modifier.width(14.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(move.title, fontWeight = FontWeight.Bold, fontSize = 16.sp, color = BoxColors.Ink)
                                Text(
                                    "Started ${DateFormat.getDateInstance(DateFormat.MEDIUM).format(Date(move.createdAtMs))}",
                                    fontSize = 13.sp,
                                    color = BoxColors.Muted
                                )
                            }
                            IconButton(onClick = { scope.launch { app.repository.deleteMove(move.id) } }) {
                                Icon(Icons.Default.DeleteOutline, contentDescription = "Delete move", tint = BoxColors.Muted)
                            }
                            Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null, tint = BoxColors.Muted)
                        }
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MoveDetailScreen(
    moveId: String,
    onBack: () -> Unit,
    onOpenSearch: () -> Unit,
    onOpenMoveDay: () -> Unit,
    onOpenChecklist: () -> Unit,
    onOpenRoom: (String) -> Unit,
    onAddBox: () -> Unit
) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val moves by app.repository.observeMoves().collectAsState(initial = emptyList())
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())
    val boxes by app.repository.observeBoxes(moveId).collectAsState(initial = emptyList())
    val moveTitle = moves.firstOrNull { it.id == moveId }?.title ?: "Move"

    var showAddRoom by remember { mutableStateOf(false) }
    var roomName by remember { mutableStateOf("") }
    var selectedIconIdx by remember { mutableIntStateOf(0) }

    if (showAddRoom) {
        AlertDialog(
            onDismissRequest = { showAddRoom = false },
            title = { Text("Add room") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = roomName,
                        onValueChange = { roomName = it },
                        label = { Text("Room name") },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth()
                    )
                    Text("Quick presets", fontSize = 12.sp, color = BoxColors.Muted, fontWeight = FontWeight.SemiBold)
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp), modifier = Modifier.fillMaxWidth()) {
                        RoomPresets.defaults.take(3).forEach { (preset, idx) ->
                            FilterChip(
                                selected = roomName == preset,
                                onClick = { roomName = preset; selectedIconIdx = idx },
                                label = { Text(preset, maxLines = 1) }
                            )
                        }
                    }
                }
            },
            confirmButton = {
                Button(onClick = {
                    val n = roomName.trim()
                    if (n.isNotEmpty()) {
                        showAddRoom = false
                        roomName = ""
                        scope.launch { app.repository.addRoom(moveId, n, selectedIconIdx) }
                    }
                }) { Text("Add") }
            },
            dismissButton = {
                TextButton(onClick = { showAddRoom = false }) { Text("Cancel") }
            }
        )
    }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text(moveTitle, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                actions = {
                    IconButton(onClick = onOpenSearch) { Icon(Icons.Default.Search, contentDescription = "Search") }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White,
                    actionIconContentColor = Color.White
                )
            )
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = onAddBox,
                containerColor = BoxColors.Amber,
                contentColor = Color(0xFF3A2A0A),
                icon = { Icon(Icons.Default.CameraAlt, contentDescription = null) },
                text = { Text("Snap box", fontWeight = FontWeight.Bold) }
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            item {
                Card(
                    shape = RoundedCornerShape(14.dp),
                    colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                    border = BorderStroke(1.dp, BoxColors.Hairline),
                    modifier = Modifier.fillMaxWidth().clickable(onClick = onOpenSearch)
                ) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Default.Search, contentDescription = null, tint = BoxColors.Teal)
                        Spacer(Modifier.width(10.dp))
                        Text("Search any item (e.g. \"coffee\", \"cables\")...", color = BoxColors.Muted, fontSize = 15.sp)
                    }
                }
            }

            item {
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                    Card(
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = BoxColors.SurfaceLow),
                        border = BorderStroke(1.dp, BoxColors.Hairline),
                        modifier = Modifier.weight(1f).clickable(onClick = onOpenMoveDay)
                    ) {
                        Column(modifier = Modifier.padding(14.dp)) {
                            Icon(Icons.Default.LocalShipping, contentDescription = null, tint = BoxColors.Teal)
                            Spacer(Modifier.height(6.dp))
                            Text("Move-day mode", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                            Text("${boxes.count { it.status != BoxStatus.PACKED }}/${boxes.size} loaded", fontSize = 12.sp, color = BoxColors.Muted)
                        }
                    }
                    Card(
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = BoxColors.SurfaceLow),
                        border = BorderStroke(1.dp, BoxColors.Hairline),
                        modifier = Modifier.weight(1f).clickable(onClick = onOpenChecklist)
                    ) {
                        Column(modifier = Modifier.padding(14.dp)) {
                            Icon(Icons.Default.Checklist, contentDescription = null, tint = BoxColors.AmberDark)
                            Spacer(Modifier.height(6.dp))
                            Text("Checklist", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                            Text("Pre-move tasks", fontSize = 12.sp, color = BoxColors.Muted)
                        }
                    }
                }
            }

            item {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text("Rooms", fontSize = 18.sp, fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                        Text("${rooms.size} rooms · ${boxes.size} boxes", fontSize = 13.sp, color = BoxColors.Muted)
                    }
                    TextButton(onClick = { showAddRoom = true }) { Text("+ Add room") }
                }
            }

            items(rooms, key = { it.id }) { room ->
                val roomBoxes = boxes.filter { it.roomId == room.id }
                Card(
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                    border = BorderStroke(1.dp, BoxColors.Hairline),
                    modifier = Modifier.fillMaxWidth().clickable { onOpenRoom(room.id) }
                ) {
                    Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(RoomPresets.iconAt(room.iconIndex), contentDescription = null, tint = BoxColors.Teal, modifier = Modifier.size(26.dp))
                        Spacer(Modifier.width(14.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text(room.name, fontWeight = FontWeight.Bold, fontSize = 16.sp, color = BoxColors.Ink)
                            Text(
                                "${roomBoxes.size} box${if (roomBoxes.size == 1) "" else "es"} · ${roomBoxes.count { it.status == BoxStatus.UNPACKED }} unpacked",
                                fontSize = 13.sp,
                                color = BoxColors.Muted
                            )
                        }
                        Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null, tint = BoxColors.Muted)
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RoomBrowserScreen(
    moveId: String,
    roomId: String,
    onBack: () -> Unit,
    onAddBox: () -> Unit,
    onOpenBox: (String) -> Unit
) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())
    val boxes by app.repository.observeBoxes(moveId).collectAsState(initial = emptyList())
    val room = rooms.firstOrNull { it.id == roomId }
    val roomBoxes = remember(boxes, roomId) { boxes.filter { it.roomId == roomId } }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text(room?.name ?: "Room") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White
                )
            )
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = onAddBox,
                containerColor = BoxColors.Amber,
                contentColor = Color(0xFF3A2A0A),
                icon = { Icon(Icons.Default.CameraAlt, contentDescription = null) },
                text = { Text("Add box", fontWeight = FontWeight.Bold) }
            )
        }
    ) { padding ->
        if (roomBoxes.isEmpty()) {
            Column(
                modifier = Modifier.fillMaxSize().padding(padding).padding(28.dp),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Icon(Icons.Default.Inventory2, contentDescription = null, tint = BoxColors.Teal, modifier = Modifier.size(56.dp))
                Spacer(Modifier.height(12.dp))
                Text("No boxes in ${room?.name ?: "this room"} yet", fontWeight = FontWeight.Bold, fontSize = 18.sp, color = BoxColors.Ink)
                Spacer(Modifier.height(8.dp))
                Text("Tap Add box to photograph your first box before sealing.", color = BoxColors.Muted)
            }
        } else {
            LazyVerticalGrid(
                columns = GridCells.Fixed(2),
                modifier = Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(16.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                items(roomBoxes, key = { it.id }) { box ->
                    BoxGridCard(box = box, onClick = { onOpenBox(box.id) })
                }
            }
        }
    }
}

@Composable
fun BoxGridCard(box: BoxEntity, onClick: () -> Unit) {
    Card(
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
        border = BorderStroke(1.dp, BoxColors.Hairline),
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick)
    ) {
        Column {
            LocalPhotoThumb(
                path = box.photoPaths.firstOrNull(),
                boxNumber = box.number,
                modifier = Modifier.fillMaxWidth().aspectRatio(1.25f)
            )
            Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(box.label, fontWeight = FontWeight.Bold, color = BoxColors.Ink, fontSize = 15.sp)
                    Text(
                        box.status.label,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = when (box.status) {
                            BoxStatus.PACKED -> BoxColors.Teal
                            BoxStatus.IN_TRANSIT -> BoxColors.AmberDark
                            BoxStatus.UNPACKED -> BoxColors.Success
                        }
                    )
                }
                Text(
                    if (box.contents.isEmpty()) "No contents listed" else box.contents.take(3).joinToString(", "),
                    fontSize = 12.sp,
                    color = BoxColors.Muted,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SearchScreen(
    moveId: String,
    onBack: () -> Unit,
    onOpenBox: (String) -> Unit
) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())
    val boxes by app.repository.observeBoxes(moveId).collectAsState(initial = emptyList())
    val roomsById = remember(rooms) { rooms.associateBy { it.id } }

    var query by remember { mutableStateOf("") }
    val hits = remember(query, boxes, roomsById) {
        SearchService.search(query, boxes, roomsById)
    }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = {
                    OutlinedTextField(
                        value = query,
                        onValueChange = { query = it },
                        placeholder = { Text("Search items, rooms, box #...") },
                        singleLine = true,
                        trailingIcon = {
                            if (query.isNotEmpty()) {
                                IconButton(onClick = { query = "" }) {
                                    Icon(Icons.Default.Close, contentDescription = "Clear")
                                }
                            }
                        },
                        modifier = Modifier.fillMaxWidth().padding(end = 8.dp)
                    )
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = BoxColors.Card)
            )
        }
    ) { padding ->
        Column(modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)) {
            if (query.isBlank()) {
                Text("Try searching for:", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("coffee", "fragile", "monitor", "open first").forEach { chip ->
                        AssistChip(onClick = { query = chip }, label = { Text(chip) })
                    }
                }
            } else if (hits.isEmpty()) {
                Column(
                    modifier = Modifier.fillMaxSize(),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Icon(Icons.Default.SearchOff, contentDescription = null, tint = BoxColors.Muted, modifier = Modifier.size(48.dp))
                    Spacer(Modifier.height(10.dp))
                    Text("No matches for \"$query\"", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                    Text("Try another item, room name, or box number.", color = BoxColors.Muted, fontSize = 13.sp)
                }
            } else {
                LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    items(hits, key = { it.box.id }) { hit ->
                        Card(
                            shape = RoundedCornerShape(16.dp),
                            colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                            border = BorderStroke(1.dp, BoxColors.Hairline),
                            modifier = Modifier.fillMaxWidth().clickable { onOpenBox(hit.box.id) }
                        ) {
                            Row(modifier = Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                                LocalPhotoThumb(
                                    path = hit.box.photoPaths.firstOrNull(),
                                    boxNumber = hit.box.number,
                                    modifier = Modifier.size(64.dp).clip(RoundedCornerShape(10.dp))
                                )
                                Spacer(Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(hit.locationLabel, fontWeight = FontWeight.Bold, fontSize = 16.sp, color = BoxColors.Teal)
                                    Text(
                                        hit.box.contents.joinToString(", "),
                                        fontSize = 13.sp,
                                        color = BoxColors.Ink,
                                        maxLines = 2,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                    if (hit.box.notes.isNotEmpty()) {
                                        Text(hit.box.notes.joinToString(" · "), fontSize = 12.sp, color = BoxColors.AmberDark, fontWeight = FontWeight.SemiBold)
                                    }
                                }
                                Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null, tint = BoxColors.Muted)
                            }
                        }
                    }
                }
            }
        }
    }
}
