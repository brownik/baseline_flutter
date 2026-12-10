package com.brownik.baseline.core.model.social

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class SocialTypeData(
    val type: String = "",
) : BaseSerializable