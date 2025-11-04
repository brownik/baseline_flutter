package com.brownik.baseline.model.common.permission

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class RequestPermissionData(
    val permissionNames: List<String>
) : BaseSerializable