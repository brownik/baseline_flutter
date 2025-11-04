package com.brownik.baseline.model.social

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class SocialTypeData(
    val type: String = "",
) : BaseSerializable