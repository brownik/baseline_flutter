package com.brownik.baseline.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateButtonData(
    val title: String,
    val link: KakaoShareTemplateLinkData? = null,
) : BaseSerializable