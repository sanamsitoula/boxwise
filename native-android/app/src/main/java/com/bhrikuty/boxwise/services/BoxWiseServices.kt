package com.bhrikuty.boxwise.services

import android.content.Context
import android.net.Uri
import com.bhrikuty.boxwise.data.BoxEntity
import com.bhrikuty.boxwise.data.RoomEntity
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.label.ImageLabeling
import com.google.mlkit.vision.label.defaults.ImageLabelerOptions
import kotlinx.coroutines.suspendCancellableCoroutine
import java.io.File
import kotlin.coroutines.resume
import kotlin.math.max

data class SearchHit(
    val box: BoxEntity,
    val room: RoomEntity?,
    val score: Double
) {
    val locationLabel: String
        get() = if (room == null) box.label else "${box.label} — ${room.name}"
}

object SearchService {
    fun search(
        rawQuery: String,
        boxes: List<BoxEntity>,
        roomsById: Map<String, RoomEntity> = emptyMap()
    ): List<SearchHit> {
        val query = rawQuery.lowercase().trim()
        if (query.isEmpty()) return emptyList()
        val terms = query.split(Regex("\\s+")).filter { it.isNotEmpty() }
        if (terms.isEmpty()) return emptyList()

        val hits = mutableListOf<SearchHit>()
        for (box in boxes) {
            val tokens = buildSet {
                box.contents.forEach { addAll(tokenize(it)) }
                box.notes.forEach { addAll(tokenize(it)) }
                addAll(tokenize(box.label))
                if (box.number.toString() == rawQuery.trim()) add(box.number.toString())
                roomsById[box.roomId]?.let { addAll(tokenize(it.name)) }
            }
            var sum = 0.0
            for (term in terms) {
                sum += bestTokenScore(term, tokens)
            }
            if (sum <= 0.0) continue
            hits.add(SearchHit(box = box, room = roomsById[box.roomId], score = sum / terms.size))
        }
        return hits.sortedByDescending { it.score }
    }

    private fun tokenize(s: String): List<String> =
        s.lowercase().trim().split(Regex("[\\s,;]+")).filter { it.isNotEmpty() }

    private fun bestTokenScore(term: String, tokens: Set<String>): Double {
        var best = 0.0
        for (t in tokens) {
            val s = when {
                t == term -> 1.0
                t.startsWith(term) -> 0.85
                t.contains(term) -> 0.70
                isSubsequence(term, t) -> 0.45
                else -> 0.0
            }
            best = max(best, s)
        }
        return best
    }

    private fun isSubsequence(needle: String, haystack: String): Boolean {
        if (needle.isEmpty()) return true
        if (needle.length >= haystack.length) return haystack.contains(needle)
        var i = 0
        for (ch in haystack) {
            if (i < needle.length && ch == needle[i]) i++
        }
        return i == needle.length
    }
}

object ObjectDetectionService {
    suspend fun suggestContents(context: Context, imagePath: String): List<String> {
        return try {
            val file = File(imagePath)
            if (!file.exists()) return emptyList()
            val inputImage = InputImage.fromFilePath(context, Uri.fromFile(file))
            val labeler = ImageLabeling.getClient(
                ImageLabelerOptions.Builder()
                    .setConfidenceThreshold(0.55f)
                    .build()
            )
            suspendCancellableCoroutine { cont ->
                labeler.process(inputImage)
                    .addOnSuccessListener { labels ->
                        val items = labels
                            .map { it.text.replace('_', ' ').trim().replaceFirstChar { c -> c.uppercase() } }
                            .filter { it.isNotEmpty() }
                            .distinct()
                            .sorted()
                        labeler.close()
                        if (cont.isActive) cont.resume(items)
                    }
                    .addOnFailureListener {
                        labeler.close()
                        if (cont.isActive) cont.resume(emptyList())
                    }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }
}
