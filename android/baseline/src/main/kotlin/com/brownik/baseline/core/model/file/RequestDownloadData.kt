package com.brownik.baseline.core.model.file

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class RequestDownloadData(
    val downloadPath: String,
    val fileUrl: String,
    val fileName: String,
) : BaseSerializable