package com.brownik.baseline.util.extension

import kotlinx.serialization.json.Json

inline fun <reified T> String.decodeFromString(): T {
    return Json.decodeFromString<T>(this)
}
