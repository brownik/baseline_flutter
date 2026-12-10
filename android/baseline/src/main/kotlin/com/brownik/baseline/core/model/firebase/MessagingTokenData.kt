package com.brownik.baseline.core.model.firebase

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class MessagingTokenData(
    val token: String,
) : BaseSerializable