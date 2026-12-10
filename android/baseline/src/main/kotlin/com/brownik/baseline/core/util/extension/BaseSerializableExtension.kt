package com.brownik.baseline.core.util.extension

import kotlinx.serialization.PolymorphicSerializer
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.baseJson

inline fun <reified T : BaseSerializable> T.encodeToJsonElement(): JsonElement {
    return baseJson.encodeToJsonElement(PolymorphicSerializer(BaseSerializable::class), this)
}

inline fun <reified T : BaseSerializable> T.encodeToString(): String {
    return baseJson.encodeToString(PolymorphicSerializer(BaseSerializable::class), this)
}

inline fun <reified T : BaseSerializable> T.toJsonObject(): JsonObject {
    return baseJson.encodeToJsonElement(PolymorphicSerializer(BaseSerializable::class), this).jsonObject
}