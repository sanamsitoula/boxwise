package com.bhrikuty.boxwise.ui.screens

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.PhotoLibrary
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.InputChip
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import com.bhrikuty.boxwise.BoxWiseApp
import com.bhrikuty.boxwise.data.BoxStatus
import com.bhrikuty.boxwise.data.RoomPresets
import com.bhrikuty.boxwise.data.encodeList
import com.bhrikuty.boxwise.services.ObjectDetectionService
import com.bhrikuty.boxwise.theme.BoxColors
import kotlinx.coroutines.launch
import java.io.File

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun AddBoxScreen(
    moveId: String,
    initialRoomId: String?,
    onBack: () -> Unit,
    onSaved: (String) -> Unit
) {
    val context = LocalContext.current
    val app = context.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())

    var selectedRoomId by remember(initialRoomId, rooms) {
        mutableStateOf(initialRoomId ?: rooms.firstOrNull()?.id.orEmpty())
    }
    val photoPaths = remember { mutableStateListOf<String>() }
    val contents = remember { mutableStateListOf<String>() }
    val notes = remember { mutableStateListOf<String>() }
    var itemInput by remember { mutableStateOf("") }
    var recognizing by remember { mutableStateOf(false) }
    var pendingCameraPath by remember { mutableStateOf<String?>(null) }

    fun processNewPhoto(path: String) {
        photoPaths.add(path)
        if (photoPaths.size == 1) {
            recognizing = true
            scope.launch {
                val detected = ObjectDetectionService.suggestContents(context, path)
                detected.forEach { d -> if (!contents.contains(d)) contents.add(d) }
                recognizing = false
            }
        }
    }

    val cameraLauncher = rememberLauncherForActivityResult(ActivityResultContracts.TakePicture()) { ok ->
        val p = pendingCameraPath
        if (ok && p != null && File(p).exists()) {
            processNewPhoto(p)
        }
    }

    fun launchCamera() {
        val dir = File(context.filesDir, "box_photos").apply { mkdirs() }
        val file = File(dir, "cam_${System.currentTimeMillis()}.jpg")
        pendingCameraPath = file.absolutePath
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", file)
        cameraLauncher.launch(uri)
    }

    val camPermLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) launchCamera()
    }

    val pickerLauncher = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) {
            app.repository.copyUriToInternalPhoto(uri)?.let { processNewPhoto(it) }
        }
    }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text("Add a box") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White
                )
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            item {
                Text("Room", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(6.dp))
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    rooms.forEach { r ->
                        FilterChip(
                            selected = selectedRoomId == r.id,
                            onClick = { selectedRoomId = r.id },
                            label = { Text(r.name) }
                        )
                    }
                }
            }

            item {
                Text("1. Snap or pick a photo", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                    Button(
                        onClick = {
                            val ok = ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
                            if (ok) launchCamera() else camPermLauncher.launch(Manifest.permission.CAMERA)
                        },
                        modifier = Modifier.weight(1f).height(50.dp),
                        shape = RoundedCornerShape(14.dp)
                    ) {
                        Icon(Icons.Default.CameraAlt, contentDescription = null)
                        Spacer(Modifier.width(6.dp))
                        Text("Camera")
                    }
                    OutlinedButton(
                        onClick = {
                            pickerLauncher.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                        },
                        modifier = Modifier.weight(1f).height(50.dp),
                        shape = RoundedCornerShape(14.dp)
                    ) {
                        Icon(Icons.Default.PhotoLibrary, contentDescription = null)
                        Spacer(Modifier.width(6.dp))
                        Text("Gallery")
                    }
                }
                if (recognizing) {
                    Spacer(Modifier.height(10.dp))
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        CircularProgressIndicator(modifier = Modifier.size(18.dp), strokeWidth = 2.dp)
                        Text("Detecting items on-device...", fontSize = 13.sp, color = BoxColors.Teal)
                    }
                }
                if (photoPaths.isNotEmpty()) {
                    Spacer(Modifier.height(10.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        photoPaths.forEach { p ->
                            LocalPhotoThumb(path = p, boxNumber = 0, modifier = Modifier.size(86.dp).clip(RoundedCornerShape(12.dp)))
                        }
                    }
                }
            }

            item {
                Text("2. What's inside?", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(6.dp))
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = itemInput,
                        onValueChange = { itemInput = it },
                        label = { Text("Add item (e.g. Coffee machine)") },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                    Button(onClick = {
                        val v = itemInput.trim()
                        if (v.isNotEmpty() && !contents.contains(v)) contents.add(v)
                        itemInput = ""
                    }) { Icon(Icons.Default.Add, contentDescription = "Add") }
                }
                if (contents.isNotEmpty()) {
                    Spacer(Modifier.height(8.dp))
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        contents.forEach { item ->
                            InputChip(
                                selected = true,
                                onClick = { contents.remove(item) },
                                label = { Text(item) },
                                trailingIcon = { Icon(Icons.Default.Close, contentDescription = "Remove", modifier = Modifier.size(16.dp)) }
                            )
                        }
                    }
                }
            }

            item {
                Text("3. Labels (optional)", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(6.dp))
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("Fragile", "Open first", "Heavy", "Keep dry").forEach { tag ->
                        val active = notes.contains(tag)
                        FilterChip(
                            selected = active,
                            onClick = { if (active) notes.remove(tag) else notes.add(tag) },
                            label = { Text(tag) }
                        )
                    }
                }
            }

            item {
                Button(
                    onClick = {
                        val rId = selectedRoomId.ifEmpty { rooms.firstOrNull()?.id.orEmpty() }
                        if (rId.isNotEmpty() && (photoPaths.isNotEmpty() || contents.isNotEmpty())) {
                            scope.launch {
                                app.repository.addBox(moveId, rId, photoPaths.toList(), contents.toList(), notes.toList())
                                onSaved(rId)
                            }
                        }
                    },
                    enabled = photoPaths.isNotEmpty() || contents.isNotEmpty(),
                    modifier = Modifier.fillMaxWidth().height(54.dp),
                    shape = RoundedCornerShape(14.dp)
                ) {
                    Text("Save box", fontWeight = FontWeight.Bold, fontSize = 16.sp)
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun BoxDetailScreen(
    moveId: String,
    boxId: String,
    onBack: () -> Unit
) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val boxes by app.repository.observeBoxes(moveId).collectAsState(initial = emptyList())
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())
    val box = boxes.firstOrNull { it.id == boxId } ?: return
    val roomName = rooms.firstOrNull { it.id == box.roomId }?.name

    var scale by remember { mutableFloatStateOf(1f) }
    var newItem by remember { mutableStateOf("") }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text(if (roomName != null) "${box.label} — $roomName" else box.label) },
                actions = {
                    IconButton(onClick = {
                        scope.launch { app.repository.deleteBox(box.id); onBack() }
                    }) { Icon(Icons.Default.DeleteOutline, contentDescription = "Delete box") }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White,
                    actionIconContentColor = Color.White
                )
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            item {
                val photoPath = box.photoPaths.firstOrNull()
                val bmp = remember(photoPath) {
                    if (!photoPath.isNullOrBlank() && File(photoPath).exists()) {
                        BitmapFactory.decodeFile(photoPath)?.asImageBitmap()
                    } else null
                }
                Card(
                    shape = RoundedCornerShape(18.dp),
                    border = BorderStroke(1.dp, BoxColors.Hairline),
                    modifier = Modifier.fillMaxWidth().height(250.dp)
                ) {
                    if (bmp != null) {
                        Image(
                            bitmap = bmp,
                            contentDescription = box.label,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier
                                .fillMaxSize()
                                .pointerInput(Unit) {
                                    detectTransformGestures { _, _, zoom, _ ->
                                        scale = (scale * zoom).coerceIn(1f, 3.5f)
                                    }
                                }
                                .graphicsLayer(scaleX = scale, scaleY = scale)
                        )
                    } else {
                        LocalPhotoThumb(path = null, boxNumber = box.number, modifier = Modifier.fillMaxSize())
                    }
                }
            }

            item {
                Text("Status", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(6.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    BoxStatus.entries.forEach { st ->
                        FilterChip(
                            selected = box.status == st,
                            onClick = { scope.launch { app.repository.updateBox(box.copy(statusName = st.name)) } },
                            label = { Text(st.label) }
                        )
                    }
                }
            }

            item {
                Text("Contents", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                Spacer(Modifier.height(6.dp))
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    box.contents.forEach { c ->
                        InputChip(
                            selected = true,
                            onClick = {
                                val next = box.contents.filterNot { it == c }
                                scope.launch { app.repository.updateBox(box.copy(contentsJson = encodeList(next))) }
                            },
                            label = { Text(c) },
                            trailingIcon = { Icon(Icons.Default.Close, contentDescription = "Remove", modifier = Modifier.size(16.dp)) }
                        )
                    }
                }
                Spacer(Modifier.height(8.dp))
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = newItem,
                        onValueChange = { newItem = it },
                        label = { Text("Add item") },
                        singleLine = true,
                        modifier = Modifier.weight(1f)
                    )
                    Button(onClick = {
                        val v = newItem.trim()
                        if (v.isNotEmpty() && !box.contents.contains(v)) {
                            val next = box.contents + v
                            scope.launch { app.repository.updateBox(box.copy(contentsJson = encodeList(next))) }
                        }
                        newItem = ""
                    }) { Icon(Icons.Default.Add, contentDescription = "Add") }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MoveDayScreen(moveId: String, onBack: () -> Unit, onOpenBox: (String) -> Unit) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val rooms by app.repository.observeRooms(moveId).collectAsState(initial = emptyList())
    val boxes by app.repository.observeBoxes(moveId).collectAsState(initial = emptyList())

    val total = boxes.size
    val loaded = boxes.count { it.status != BoxStatus.PACKED }
    val unpacked = boxes.count { it.status == BoxStatus.UNPACKED }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text("Move-day mode") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White
                )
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
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                    border = BorderStroke(1.dp, BoxColors.Hairline),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("$loaded / $total boxes loaded · $unpacked unpacked", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                        LinearProgressIndicator(
                            progress = { if (total == 0) 0f else loaded.toFloat() / total },
                            modifier = Modifier.fillMaxWidth().height(8.dp).clip(RoundedCornerShape(4.dp))
                        )
                    }
                }
            }

            rooms.forEach { room ->
                val rBoxes = boxes.filter { it.roomId == room.id }
                if (rBoxes.isNotEmpty()) {
                    item(key = "hdr_${room.id}") {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Icon(RoomPresets.iconAt(room.iconIndex), contentDescription = null, tint = BoxColors.Teal)
                            Text("${room.name} (${rBoxes.count { it.status == BoxStatus.UNPACKED }}/${rBoxes.size} unpacked)", fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                        }
                    }
                    items(rBoxes, key = { it.id }) { b ->
                        Card(
                            shape = RoundedCornerShape(14.dp),
                            colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                            border = BorderStroke(1.dp, BoxColors.Hairline),
                            modifier = Modifier.fillMaxWidth().clickable { onOpenBox(b.id) }
                        ) {
                            Row(modifier = Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(b.label, fontWeight = FontWeight.Bold, color = BoxColors.Ink)
                                    Text(b.contents.take(3).joinToString(", "), fontSize = 12.sp, color = BoxColors.Muted)
                                }
                                OutlinedButton(onClick = {
                                    scope.launch { app.repository.updateBox(b.copy(statusName = b.status.next().name)) }
                                }) { Text(b.status.nextVerb) }
                            }
                        }
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ChecklistScreen(moveId: String, onBack: () -> Unit) {
    val app = LocalContext.current.applicationContext as BoxWiseApp
    val scope = rememberCoroutineScope()
    val items by app.repository.observeChecklist(moveId).collectAsState(initial = emptyList())
    var newTask by remember { mutableStateOf("") }

    LaunchedEffect(moveId) {
        app.repository.ensureChecklistSeeded(moveId)
    }

    Scaffold(
        containerColor = BoxColors.OffWhite,
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back") }
                },
                title = { Text("Pre-move checklist") },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = BoxColors.Teal,
                    titleContentColor = Color.White,
                    navigationIconContentColor = Color.White
                )
            )
        }
    ) { padding ->
        Column(modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = newTask,
                    onValueChange = { newTask = it },
                    label = { Text("Add pre-move task") },
                    singleLine = true,
                    modifier = Modifier.weight(1f)
                )
                Button(onClick = {
                    val v = newTask.trim()
                    if (v.isNotEmpty()) scope.launch { app.repository.addChecklistItem(moveId, v) }
                    newTask = ""
                }) { Icon(Icons.Default.Add, contentDescription = "Add") }
            }
            Spacer(Modifier.height(12.dp))
            LazyColumn(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                items(items, key = { it.id }) { item ->
                    Card(
                        shape = RoundedCornerShape(12.dp),
                        colors = CardDefaults.cardColors(containerColor = BoxColors.Card),
                        border = BorderStroke(1.dp, BoxColors.Hairline),
                        modifier = Modifier.fillMaxWidth().clickable {
                            scope.launch { app.repository.toggleChecklist(item) }
                        }
                    ) {
                        Row(modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
                            Checkbox(checked = item.done, onCheckedChange = { scope.launch { app.repository.toggleChecklist(item) } })
                            Text(
                                item.text,
                                modifier = Modifier.weight(1f),
                                textDecoration = if (item.done) TextDecoration.LineThrough else TextDecoration.None,
                                color = if (item.done) BoxColors.Muted else BoxColors.Ink
                            )
                            IconButton(onClick = { scope.launch { app.repository.deleteChecklistItem(item.id) } }) {
                                Icon(Icons.Default.DeleteOutline, contentDescription = "Delete", tint = BoxColors.Muted)
                            }
                        }
                    }
                }
            }
        }
    }
}
