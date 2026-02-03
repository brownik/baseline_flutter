package com.brownik.baseline.model.common

import com.brownik.baseline.model.BaseSerializable
import kotlinx.serialization.Serializable

@Serializable
data class LinkData(
    val url: String,
) : BaseSerializable