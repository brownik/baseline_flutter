package com.brownik.baseline.core.model.social

import com.brownik.baseline.core.model.BaseSerializable
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement

@Serializable
data class SnsShareData(
    val socialType: String,
    val data: JsonElement
) : BaseSerializable