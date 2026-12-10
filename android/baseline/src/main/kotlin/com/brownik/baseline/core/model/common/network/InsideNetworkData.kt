package com.brownik.baseline.core.model.common.network

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class InsideNetworkData(
    val ip: String,
    val broadcastIp: String,
) : BaseSerializable