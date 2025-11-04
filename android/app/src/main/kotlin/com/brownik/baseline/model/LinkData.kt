package com.brownik.baseline.model

import kotlinx.serialization.Serializable

@Serializable
data class LinkData(
    val url: String,
) : BaseSerializable