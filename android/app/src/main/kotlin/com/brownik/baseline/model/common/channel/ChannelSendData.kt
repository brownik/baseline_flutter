package com.brownik.baseline.model.common.channel

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import com.brownik.baseline.model.BaseSerializable

@Serializable
class ChannelSendData(
    val success: Boolean,
    val data: JsonElement? = null,
    val error: String? = null,
): BaseSerializable