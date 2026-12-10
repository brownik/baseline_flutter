package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateContentData(
    val title: String? = null,
    val description: String? = null,
    val imageUrl: String? = null,
    val link: KakaoShareTemplateLinkData? = null,
) : BaseSerializable