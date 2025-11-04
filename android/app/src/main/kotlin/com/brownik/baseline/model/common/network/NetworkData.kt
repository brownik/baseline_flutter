package com.brownik.baseline.model.common.network

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class NetworkData(
    var isWifi: Boolean = false,
    var address: String? = null
) : BaseSerializable