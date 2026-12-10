package com.brownik.baseline.core.model.common.preferences

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class PreferencesData(
    val key: String,
    val value: JsonElement? = null,
    val defaultValue: JsonElement? = null,
) : BaseSerializable