package com.brownik.baseline.model.file

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class RequestDownloadData(
    val downloadPath: String,
    val fileUrl: String,
    val fileName: String,
) : BaseSerializable