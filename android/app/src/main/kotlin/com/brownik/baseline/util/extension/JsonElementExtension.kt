package com.brownik.baseline.util.extension

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.decodeFromJsonElement

inline fun <reified T> JsonElement.deserialization(): T {
    return Json.decodeFromJsonElement<T>(this)
}