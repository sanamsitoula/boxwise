package com.bhrikuty.boxwise

import com.bhrikuty.boxwise.data.BoxEntity
import com.bhrikuty.boxwise.data.BoxStatus
import com.bhrikuty.boxwise.data.RoomEntity
import com.bhrikuty.boxwise.data.encodeList
import com.bhrikuty.boxwise.services.SearchService
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class BoxWiseUnitTests {

    @Test
    fun searchService_ranksExactMatchesHighestAndSupportsPartialQueries() {
        val kitchen = RoomEntity("r1", "m1", "Kitchen", 1, 0)
        val office = RoomEntity("r2", "m1", "Office", 5, 1)
        val b1 = BoxEntity("b1", "m1", "r1", 7, encodeList(emptyList()), encodeList(listOf("Coffee machine", "Mugs")), BoxStatus.PACKED.name, encodeList(listOf("Open first")))
        val b2 = BoxEntity("b2", "m1", "r2", 1, encodeList(emptyList()), encodeList(listOf("Monitor", "USB-C dock")), BoxStatus.UNPACKED.name, encodeList(emptyList()))

        val hits = SearchService.search("coffee", listOf(b2, b1), mapOf("r1" to kitchen, "r2" to office))
        assertEquals(1, hits.size)
        assertEquals("b1", hits.first().box.id)
        assertEquals(1.0, hits.first().score, 1e-6)
        assertTrue(hits.first().locationLabel.contains("Kitchen"))
    }

    @Test
    fun boxStatus_cyclesCorrectlyForMoveDay() {
        assertEquals(BoxStatus.IN_TRANSIT, BoxStatus.PACKED.next())
        assertEquals(BoxStatus.UNPACKED, BoxStatus.IN_TRANSIT.next())
        assertEquals(BoxStatus.PACKED, BoxStatus.UNPACKED.next())
    }
}
