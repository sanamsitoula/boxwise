package com.bhrikuty.boxwise.data

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.net.Uri
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bathtub
import androidx.compose.material.icons.filled.Bed
import androidx.compose.material.icons.filled.Chair
import androidx.compose.material.icons.filled.ChildCare
import androidx.compose.material.icons.filled.Deck
import androidx.compose.material.icons.filled.DesktopWindows
import androidx.compose.material.icons.filled.Dining
import androidx.compose.material.icons.filled.Garage
import androidx.compose.material.icons.filled.Kitchen
import androidx.compose.material.icons.filled.Label
import androidx.compose.material.icons.filled.Toys
import androidx.compose.material.icons.filled.Weekend
import androidx.compose.material.icons.filled.Yard
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import kotlinx.coroutines.flow.Flow
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

enum class BoxStatus(val label: String, val nextVerb: String, val stage: Int) {
    PACKED("Packed", "Mark loaded", 0),
    IN_TRANSIT("In transit", "Mark unloaded", 1),
    UNPACKED("Unpacked", "Reset to packed", 2);

    fun next(): BoxStatus = when (this) {
        PACKED -> IN_TRANSIT
        IN_TRANSIT -> UNPACKED
        UNPACKED -> PACKED
    }
}

object RoomPresets {
    val icons: List<ImageVector> = listOf(
        Icons.Default.Label,
        Icons.Default.Kitchen,
        Icons.Default.Bed,
        Icons.Default.Weekend,
        Icons.Default.Bathtub,
        Icons.Default.DesktopWindows,
        Icons.Default.Garage,
        Icons.Default.Dining,
        Icons.Default.ChildCare,
        Icons.Default.Chair,
        Icons.Default.Toys,
        Icons.Default.Yard,
        Icons.Default.Deck
    )

    val defaults: List<Pair<String, Int>> = listOf(
        "Kitchen" to 1,
        "Bedroom" to 2,
        "Living Room" to 3,
        "Bathroom" to 4,
        "Office" to 5,
        "Garage" to 6,
        "Dining Room" to 7,
        "Kids Room" to 8
    )

    fun iconAt(index: Int): ImageVector = icons.getOrElse(index) { icons.first() }
}

object ChecklistPresets {
    val defaults = listOf(
        "Book movers / reserve truck",
        "Order boxes & packing supplies",
        "Notify landlord / submit notice",
        "Set up utilities at new address",
        "Submit change of address (mail redirect)",
        "Update address on bank, IDs, subscriptions",
        "Transfer / set up internet",
        "Pack an \"open first\" essentials box",
        "Deep clean old place",
        "Return keys"
    )
}

@Entity(tableName = "moves")
data class MoveEntity(
    @PrimaryKey val id: String,
    val title: String,
    val createdAtMs: Long = System.currentTimeMillis()
)

@Entity(tableName = "rooms")
data class RoomEntity(
    @PrimaryKey val id: String,
    val moveId: String,
    val name: String,
    val iconIndex: Int,
    val sortOrder: Int
)

@Entity(tableName = "boxes")
data class BoxEntity(
    @PrimaryKey val id: String,
    val moveId: String,
    val roomId: String,
    val number: Int,
    val photoPathsJson: String,
    val contentsJson: String,
    val statusName: String,
    val notesJson: String,
    val createdAtMs: Long = System.currentTimeMillis()
) {
    val status: BoxStatus
        get() = BoxStatus.entries.find { it.name == statusName } ?: BoxStatus.PACKED

    val photoPaths: List<String> get() = decodeList(photoPathsJson)
    val contents: List<String> get() = decodeList(contentsJson)
    val notes: List<String> get() = decodeList(notesJson)
    val label: String get() = "Box $number"
}

@Entity(tableName = "checklist_items")
data class ChecklistItemEntity(
    @PrimaryKey val id: String,
    val moveId: String,
    val text: String,
    val done: Boolean = false,
    val sortOrder: Int = 0
)

private const val LIST_SEP = "\u001F"

fun encodeList(items: List<String>): String =
    items.map { it.replace(LIST_SEP, " ").trim() }.filter { it.isNotEmpty() }.joinToString(LIST_SEP)

fun decodeList(raw: String): List<String> {
    if (raw.isBlank()) return emptyList()
    return raw.split(LIST_SEP).map { it.trim() }.filter { it.isNotEmpty() }
}

@Dao
interface BoxWiseDao {
    @Query("SELECT * FROM moves ORDER BY createdAtMs DESC")
    fun observeMoves(): Flow<List<MoveEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertMove(move: MoveEntity)

    @Query("DELETE FROM moves WHERE id = :moveId")
    suspend fun deleteMove(moveId: String)

    @Query("SELECT * FROM rooms WHERE moveId = :moveId ORDER BY sortOrder ASC")
    fun observeRooms(moveId: String): Flow<List<RoomEntity>>

    @Query("SELECT COUNT(*) FROM rooms WHERE moveId = :moveId")
    suspend fun countRooms(moveId: String): Int

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertRoom(room: RoomEntity)

    @Query("DELETE FROM rooms WHERE id = :roomId")
    suspend fun deleteRoom(roomId: String)

    @Query("SELECT * FROM boxes WHERE moveId = :moveId ORDER BY number ASC")
    fun observeBoxes(moveId: String): Flow<List<BoxEntity>>

    @Query("SELECT COALESCE(MAX(number), 0) FROM boxes WHERE roomId = :roomId")
    suspend fun maxBoxNumberInRoom(roomId: String): Int

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertBox(box: BoxEntity)

    @Query("DELETE FROM boxes WHERE id = :boxId")
    suspend fun deleteBox(boxId: String)

    @Query("DELETE FROM boxes WHERE moveId = :moveId")
    suspend fun deleteBoxesForMove(moveId: String)

    @Query("DELETE FROM rooms WHERE moveId = :moveId")
    suspend fun deleteRoomsForMove(moveId: String)

    @Query("DELETE FROM boxes WHERE roomId = :roomId")
    suspend fun deleteBoxesForRoom(roomId: String)

    @Query("SELECT * FROM checklist_items WHERE moveId = :moveId ORDER BY sortOrder ASC")
    fun observeChecklist(moveId: String): Flow<List<ChecklistItemEntity>>

    @Query("SELECT COUNT(*) FROM checklist_items WHERE moveId = :moveId")
    suspend fun countChecklist(moveId: String): Int

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertChecklistItem(item: ChecklistItemEntity)

    @Query("DELETE FROM checklist_items WHERE id = :itemId")
    suspend fun deleteChecklistItem(itemId: String)
}

@Database(
    entities = [MoveEntity::class, RoomEntity::class, BoxEntity::class, ChecklistItemEntity::class],
    version = 1,
    exportSchema = false
)
abstract class BoxWiseDatabase : RoomDatabase() {
    abstract fun dao(): BoxWiseDao

    companion object {
        @Volatile
        private var instance: BoxWiseDatabase? = null

        fun getInstance(context: Context): BoxWiseDatabase {
            return instance ?: synchronized(this) {
                instance ?: Room.databaseBuilder(
                    context.applicationContext,
                    BoxWiseDatabase::class.java,
                    "boxwise.db"
                ).build().also { instance = it }
            }
        }
    }
}

class BoxWiseRepository(private val context: Context, private val dao: BoxWiseDao) {
    fun observeMoves(): Flow<List<MoveEntity>> = dao.observeMoves()
    fun observeRooms(moveId: String): Flow<List<RoomEntity>> = dao.observeRooms(moveId)
    fun observeBoxes(moveId: String): Flow<List<BoxEntity>> = dao.observeBoxes(moveId)
    fun observeChecklist(moveId: String): Flow<List<ChecklistItemEntity>> = dao.observeChecklist(moveId)

    suspend fun createMove(title: String): String {
        val id = "move_${UUID.randomUUID().toString().take(8)}"
        dao.upsertMove(MoveEntity(id = id, title = title.trim()))
        // Seed default rooms for immediate convenience
        listOf("Kitchen" to 1, "Living Room" to 3, "Bedroom" to 2, "Office" to 5).forEachIndexed { idx, (name, iconIdx) ->
            dao.upsertRoom(
                RoomEntity(
                    id = "room_${UUID.randomUUID().toString().take(8)}",
                    moveId = id,
                    name = name,
                    iconIndex = iconIdx,
                    sortOrder = idx
                )
            )
        }
        return id
    }

    suspend fun renameMove(move: MoveEntity, newTitle: String) {
        dao.upsertMove(move.copy(title = newTitle.trim()))
    }

    suspend fun deleteMove(moveId: String) {
        dao.deleteBoxesForMove(moveId)
        dao.deleteRoomsForMove(moveId)
        dao.deleteMove(moveId)
    }

    suspend fun addRoom(moveId: String, name: String, iconIndex: Int): String {
        val id = "room_${UUID.randomUUID().toString().take(8)}"
        val count = dao.countRooms(moveId)
        dao.upsertRoom(RoomEntity(id = id, moveId = moveId, name = name.trim(), iconIndex = iconIndex, sortOrder = count))
        return id
    }

    suspend fun deleteRoom(roomId: String) {
        dao.deleteBoxesForRoom(roomId)
        dao.deleteRoom(roomId)
    }

    suspend fun addBox(
        moveId: String,
        roomId: String,
        photoPaths: List<String>,
        contents: List<String>,
        notes: List<String>
    ): BoxEntity {
        val nextNum = dao.maxBoxNumberInRoom(roomId) + 1
        val box = BoxEntity(
            id = "box_${UUID.randomUUID().toString().take(8)}",
            moveId = moveId,
            roomId = roomId,
            number = nextNum,
            photoPathsJson = encodeList(photoPaths),
            contentsJson = encodeList(contents),
            statusName = BoxStatus.PACKED.name,
            notesJson = encodeList(notes)
        )
        dao.upsertBox(box)
        return box
    }

    suspend fun updateBox(box: BoxEntity) = dao.upsertBox(box)
    suspend fun deleteBox(boxId: String) = dao.deleteBox(boxId)

    suspend fun ensureChecklistSeeded(moveId: String) {
        if (dao.countChecklist(moveId) == 0) {
            ChecklistPresets.defaults.forEachIndexed { i, text ->
                dao.upsertChecklistItem(
                    ChecklistItemEntity(
                        id = "ck_${UUID.randomUUID().toString().take(8)}",
                        moveId = moveId,
                        text = text,
                        done = false,
                        sortOrder = i
                    )
                )
            }
        }
    }

    suspend fun toggleChecklist(item: ChecklistItemEntity) =
        dao.upsertChecklistItem(item.copy(done = !item.done))

    suspend fun addChecklistItem(moveId: String, text: String) {
        val count = dao.countChecklist(moveId)
        dao.upsertChecklistItem(
            ChecklistItemEntity(
                id = "ck_${UUID.randomUUID().toString().take(8)}",
                moveId = moveId,
                text = text.trim(),
                done = false,
                sortOrder = count
            )
        )
    }

    suspend fun deleteChecklistItem(id: String) = dao.deleteChecklistItem(id)

    fun copyUriToInternalPhoto(uri: Uri): String? {
        return try {
            val dir = File(context.filesDir, "box_photos").apply { mkdirs() }
            val out = File(dir, "box_${System.currentTimeMillis()}_${UUID.randomUUID().toString().take(4)}.jpg")
            context.contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(out).use { output -> input.copyTo(output) }
            }
            out.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    suspend fun seedSampleMove(): String {
        val moveId = "move_sample_ktm"
        dao.upsertMove(MoveEntity(id = moveId, title = "Apartment -> New Home"))
        val rKitchen = "room_sample_kitchen"
        val rLiving = "room_sample_living"
        val rBedroom = "room_sample_bedroom"
        val rOffice = "room_sample_office"
        dao.upsertRoom(RoomEntity(rKitchen, moveId, "Kitchen", 1, 0))
        dao.upsertRoom(RoomEntity(rLiving, moveId, "Living Room", 3, 1))
        dao.upsertRoom(RoomEntity(rBedroom, moveId, "Bedroom", 2, 2))
        dao.upsertRoom(RoomEntity(rOffice, moveId, "Office", 5, 3))

        val p1 = createSamplePhoto("sample_kitchen_7.png", "COFFEE MACHINE", "#114B5F", "#E8A33D")
        val p2 = createSamplePhoto("sample_kitchen_2.png", "PLATES & MUGS", "#0A3543", "#E8A33D")
        val p3 = createSamplePhoto("sample_office_1.png", "MONITOR & CABLES", "#0A2342", "#7CCBD6")

        dao.upsertBox(
            BoxEntity(
                id = "box_s7", moveId = moveId, roomId = rKitchen, number = 7,
                photoPathsJson = encodeList(listOf(p1)),
                contentsJson = encodeList(listOf("Coffee machine", "Espresso mugs", "Kettle", "Filter papers")),
                statusName = BoxStatus.PACKED.name,
                notesJson = encodeList(listOf("Open first", "Fragile"))
            )
        )
        dao.upsertBox(
            BoxEntity(
                id = "box_s2", moveId = moveId, roomId = rKitchen, number = 2,
                photoPathsJson = encodeList(listOf(p2)),
                contentsJson = encodeList(listOf("Dinner plates", "Glass bowls", "Cutlery tray")),
                statusName = BoxStatus.IN_TRANSIT.name,
                notesJson = encodeList(listOf("Fragile", "Heavy"))
            )
        )
        dao.upsertBox(
            BoxEntity(
                id = "box_s1", moveId = moveId, roomId = rOffice, number = 1,
                photoPathsJson = encodeList(listOf(p3)),
                contentsJson = encodeList(listOf("27-inch Monitor", "USB-C dock", "Mechanical keyboard", "Laptop stand")),
                statusName = BoxStatus.UNPACKED.name,
                notesJson = encodeList(listOf("Fragile", "Keep dry"))
            )
        )
        dao.upsertBox(
            BoxEntity(
                id = "box_s3", moveId = moveId, roomId = rLiving, number = 3,
                photoPathsJson = encodeList(emptyList()),
                contentsJson = encodeList(listOf("Throw blankets", "Board games", "TV remote", "HDMI cables")),
                statusName = BoxStatus.IN_TRANSIT.name,
                notesJson = encodeList(listOf("Open first"))
            )
        )
        ensureChecklistSeeded(moveId)
        return moveId
    }

    private fun createSamplePhoto(name: String, label: String, bgHex: String, accentHex: String): String {
        val dir = File(context.filesDir, "box_photos").apply { mkdirs() }
        val f = File(dir, name)
        if (!f.exists()) {
            val bmp = Bitmap.createBitmap(640, 480, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            val p = Paint(Paint.ANTI_ALIAS_FLAG)
            p.color = android.graphics.Color.parseColor(bgHex)
            canvas.drawRect(0f, 0f, 640f, 480f, p)
            p.color = android.graphics.Color.parseColor("#FAF6EE")
            canvas.drawRoundRect(70f, 60f, 570f, 420f, 28f, 28f, p)
            p.color = android.graphics.Color.parseColor(accentHex)
            canvas.drawRect(250f, 60f, 390f, 165f, p)
            p.color = android.graphics.Color.parseColor("#1F2A33")
            p.textAlign = Paint.Align.CENTER
            p.textSize = 36f
            p.isFakeBoldText = true
            canvas.drawText(label, 320f, 295f, p)
            FileOutputStream(f).use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
            bmp.recycle()
        }
        return f.absolutePath
    }
}
