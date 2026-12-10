package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateButtonData(
    val title: String,
    val link: KakaoShareTemplateLinkData? = null,
) : BaseSerializable