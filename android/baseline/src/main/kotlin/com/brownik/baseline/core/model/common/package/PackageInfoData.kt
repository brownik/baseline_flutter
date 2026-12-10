package com.brownik.baseline.core.model.common.`package`

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class PackageInfoData(
    val packageName: String,
    val versionName: String,
    val versionCode: String,
) : BaseSerializable