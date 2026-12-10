package com.brownik.baseline.core.model.common

import com.brownik.baseline.core.model.BaseSerializable
import kotlinx.serialization.Serializable

@Serializable
data class LinkData(
    val url: String,
) : BaseSerializable