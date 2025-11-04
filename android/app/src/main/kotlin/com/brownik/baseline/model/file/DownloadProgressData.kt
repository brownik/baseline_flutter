package com.brownik.baseline.model.file

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class DownloadProgressData(
    val isComplete: Boolean = false,
    val progress: Int = 0,
    val errorMessage: String? = null,
) : BaseSerializable