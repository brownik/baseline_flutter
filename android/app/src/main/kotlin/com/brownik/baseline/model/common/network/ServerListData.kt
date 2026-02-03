package com.brownik.baseline.model.common.network

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class ServerListData(
    var baseServer: String = "",
    var devServer: Map<String, String>,
) : BaseSerializable