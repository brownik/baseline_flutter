package com.brownik.baseline.core.model.common.channel

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
class ChannelSendData(
    val success: Boolean,
    val data: JsonElement? = null,
    val error: String? = null,
): BaseSerializable