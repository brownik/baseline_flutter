package com.brownik.baseline.core.model.common.permission

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class RequestPermissionData(
    val permissionNames: List<String>
) : BaseSerializable