package com.brownik.baseline.core.util.extension

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.decodeFromJsonElement

val json = Json {
    ignoreUnknownKeys = true
}

inline fun <reified T> JsonElement.deserialization(): T {
    return json.decodeFromJsonElement<T>(this)
}