package com.brownik.baseline.model.firebase

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class RemoteConfigData(
    val key: String,
) : BaseSerializable