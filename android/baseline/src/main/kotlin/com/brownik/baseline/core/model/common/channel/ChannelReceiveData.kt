package com.brownik.baseline.core.model.common.channel

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class ChannelReceiveData(
    val key: String,
    val data: JsonElement? = null,
) : BaseSerializable