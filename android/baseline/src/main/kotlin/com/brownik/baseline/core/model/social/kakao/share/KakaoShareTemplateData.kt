package com.brownik.baseline.core.model.social.kakao.share

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonObject
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateData(
    val templateType: String,
    val templateData: JsonObject
) : BaseSerializable