package com.brownik.baseline.core.model.common

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable
import kotlinx.serialization.SerialName

@Serializable
sealed class LocationData : BaseSerializable {
    abstract val lat: String
    abstract val lng: String
}

@Serializable
@SerialName("OpenMapData")
data class OpenMapData(
    override val lat: String,
    override val lng: String,
    val socialType: String? = "",
) : LocationData()

@Serializable
@SerialName("OpenNaviData")
data class OpenNaviData(
    override val lat: String,
    override val lng: String,
    val title: String? = "",
    val socialType: String? = "",
) : LocationData()