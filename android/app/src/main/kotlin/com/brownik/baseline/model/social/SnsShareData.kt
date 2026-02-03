package com.brownik.baseline.model.social

import com.brownik.baseline.model.BaseSerializable
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement

@Serializable
data class SnsShareData(
    val socialType: String,
    val data: JsonElement
) : BaseSerializable