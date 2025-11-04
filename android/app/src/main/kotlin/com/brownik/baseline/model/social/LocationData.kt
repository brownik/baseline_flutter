package com.brownik.baseline.model.social

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class LocationData(
    val type: String,
    val lat: String,
    val lng: String,
) : BaseSerializable