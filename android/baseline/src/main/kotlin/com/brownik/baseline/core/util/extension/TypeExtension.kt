package com.brownik.baseline.core.util.extension

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.encodeToJsonElement
import kotlinx.serialization.json.jsonObject

inline fun <reified T> T.encodeToJsonElement(): JsonElement {
    return Json.encodeToJsonElement(this)
}

inline fun <reified T> T.encodeToString(): String {
    return Json.encodeToString(this)
}

inline fun <reified T> T.toJsonObject(): JsonObject {
    return Json.encodeToJsonElement(this).jsonObject
}