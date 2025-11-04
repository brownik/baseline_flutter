package com.brownik.baseline.model.common.network

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class InsideNetworkData(
    val ip: String,
    val broadcastIp: String,
) : BaseSerializable