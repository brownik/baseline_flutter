package com.brownik.baseline.core.model.common.permission

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class ResultPermissionData(
    val granted: Boolean,
    val deniedList: List<String> = emptyList(),
) : BaseSerializable