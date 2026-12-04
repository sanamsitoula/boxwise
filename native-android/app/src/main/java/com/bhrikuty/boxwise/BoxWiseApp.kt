package com.bhrikuty.boxwise

import android.app.Application
import com.bhrikuty.boxwise.data.BoxWiseDatabase
import com.bhrikuty.boxwise.data.BoxWiseRepository

class BoxWiseApp : Application() {
    val database: BoxWiseDatabase by lazy { BoxWiseDatabase.getInstance(this) }
    val repository: BoxWiseRepository by lazy { BoxWiseRepository(this, database.dao()) }
}
