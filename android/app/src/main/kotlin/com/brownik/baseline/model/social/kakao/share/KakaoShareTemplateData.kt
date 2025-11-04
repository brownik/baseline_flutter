package com.brownik.baseline.model.social.kakao.share

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonObject
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateData(
    val templateType: String,
    val templateData: JsonObject
) : BaseSerializable